variable "location" {
  type    = string
  default = "southeastasia3" # Southeast Asia 3, Johor, Malaysia
}

variable "vm_size" {
  description = "Free-tier sizes to try in order: Standard_B2ats_v2, Standard_B1s"
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/azure_lab.pub"
}