locals {
  resource_name_pattern = "^[a-z]([a-z0-9-]{0,61}[a-z0-9])?$"

  rfc1918 = {
    "10.0.0.0"    = 8
    "172.16.0.0"  = 12
    "192.168.0.0" = 16
  }

  cidrs = merge(
    { for name, subnet in var.subnets : "subnets.${name}" => try(subnet.ip_cidr_range, null) },
    var.private_services_access == null ? {} : {
      private_services_access = var.private_services_access.ip_cidr_range
    }
  )

  ranges = {
    for key, cidr in local.cidrs : key => {
      address       = try(cidrhost(cidr, 0), null)
      prefix_length = try(tonumber(split("/", cidr)[1]), null)
    }
  }

  # Reconstruct the CIDR to reject host bits and noncanonical spellings.
  invalid_ranges = [
    for key, block in local.ranges : key if !try(
      local.cidrs[key] == "${block.address}/${block.prefix_length}" &&
      block.prefix_length <= (key == "private_services_access" ? 24 : 29) &&
      anytrue([
        for base, prefix in local.rfc1918 :
        block.prefix_length >= prefix && cidrhost("${block.address}/${prefix}", 0) == base
      ]),
      false
    )
  ]

  # Check both directions because either range can contain the other.
  overlapping_ranges = length(local.invalid_ranges) == 0 ? distinct(flatten([
    for key, block in local.ranges : [
      for other_key, other in local.ranges : join(" and ", sort([key, other_key]))
      if key != other_key && cidrhost("${other.address}/${block.prefix_length}", 0) == block.address
    ]
  ])) : []
}
