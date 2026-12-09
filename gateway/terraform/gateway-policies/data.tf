# The APIM instance and the Content Safety account are owned by other stacks (gateway/sandbox, or the platform's
# own infrastructure): looked up, never changed.
data "azurerm_api_management" "this" {
  name                = local.env.gateway.apim_name
  resource_group_name = local.env.gateway.resource_group
}

# Account the model-content-safety fragment calls (GitHub variables CONTENT_SAFETY_ACCOUNT, _RESOURCE_GROUP): an Azure
# AI Content Safety account, or a Foundry resource (kind AIServices: its endpoint serves the same Content Safety API).
# APIM's identities need "Cognitive Services User" or "Foundry User" on it (the same data permissions).
data "azurerm_cognitive_account" "content_safety" {
  name                = local.content_safety.account_name
  resource_group_name = local.content_safety.resource_group

  lifecycle {
    precondition {
      condition     = local.content_safety_set
      error_message = "Environment ${var.environment} needs the Azure AI Content Safety account the gateway checks prompts with: GitHub variables CONTENT_SAFETY_ACCOUNT and CONTENT_SAFETY_RESOURCE_GROUP."
    }
    postcondition {
      condition     = contains(["ContentSafety", "AIServices"], self.kind)
      error_message = "CONTENT_SAFETY_ACCOUNT must be an Azure AI Content Safety account (kind ContentSafety) or a Foundry resource (kind AIServices)."
    }
  }
}

# Account the agent-pii fragment calls for PII detection (optional: GitHub variables LANGUAGE_ACCOUNT and
# LANGUAGE_RESOURCE_GROUP): an Azure AI Language account, or a Foundry resource (kind AIServices: its endpoint serves
# the same Language API). APIM's identities need "Cognitive Services User" or "Foundry User" on it
# (gateway/test-setup/5-language-pii.sh for a Language account).
data "azurerm_cognitive_account" "language" {
  count               = local.language_set ? 1 : 0
  name                = var.language_account
  resource_group_name = var.language_resource_group

  lifecycle {
    postcondition {
      condition     = contains(["TextAnalytics", "AIServices"], self.kind)
      error_message = "LANGUAGE_ACCOUNT must be an Azure AI Language account (kind TextAnalytics) or a Foundry resource (kind AIServices)."
    }
  }
}
