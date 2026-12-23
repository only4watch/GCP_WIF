variable "project_id" { type = string }
variable "region" {
  type    = string
  default = "us-central1"
}
variable "env" {
  type = string
  validation {
    condition     = contains(["dev", "prod"], var.env)
    error_message = "env must be dev or prod."
  }
}
variable "subnets" {
  type = map(object({ cidr = string }))
}
variable "web_size" {
  type    = number
  default = 2
}
