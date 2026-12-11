resource "google_org_policy_policy" "main" {
  name            = "${var.parent}/policies/${var.constraint_name}"
  parent          = var.parent
  deletion_policy = "DELETE"

  spec {
    rules {
      enforce = var.enforce ? "TRUE" : "FALSE"
    }
  }
}
