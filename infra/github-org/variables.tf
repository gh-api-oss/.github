variable "state_passphrase" {
  description = "A persistent random 32-byte hex passphrase, kept separately from the encrypted state."
  type        = string
  sensitive   = true
  nullable    = false

  validation {
    condition     = can(regex("^[0-9a-f]{64}$", var.state_passphrase))
    error_message = "Provide a 64-character lowercase hexadecimal passphrase."
  }
}
