# 🚀 Setup Guide — Lead Capture & CRM Sync

This guide walks you through setting up the workflow from zero to production in about 45 minutes.

## Prerequisites

- [ ] n8n instance (Cloud account OR self-hosted OR desktop app)
- [ ] Airtable account (free tier is fine)
- [ ] Slack workspace with permission to create apps
- [ ] Gmail account

---

## Step 1: Airtable Setup (10 min)

### 1.1 Create a Base

1. Go to [airtable.com](https://airtable.com) → **Add a base** → **Start from scratch**
2. Name it: `Leads CRM`

### 1.2 Configure the `Leads` table

Rename `Table 1` → `Leads` and add these fields:

| Field Name | Field Type | Options |
|------------|-----------|---------|
| `Name` | Single line text | — |
| `Email` | Email | — |
| `Company` | Single line text | — |
| `Phone` | Phone number | — |
| `Source` | Single select | Website, LinkedIn, Referral, Event, Other |
| `Status` | Single select | New, Contacted, Qualified, Lost |
| `Created_At` | Date | Include time: ON |
| `Notes` | Long text | — |

> ⚠️ **Field names are case-sensitive.** Match them exactly.

### 1.3 Create Personal Access Token

1. Go to [airtable.com/create/tokens](https://airtable.com/create/tokens)
2. Click **Create new token**
3. Name: `n8n Lead Capture`
4. Scopes (all three required):
   - ✅ `data.records:read`
   - ✅ `data.records:write`
   - ✅ `schema.bases:read`  ← **Often missed, but required for n8n**
5. Access: Add your `Leads CRM` base
6. Click **Create token** and **copy it** immediately

### 1.4 Get Base ID

Open your base. The URL looks like:
```
airtable.com/appXXXXXXXXXXXXXX/...
             ↑ this is your Base ID
```

---

## Step 2: Slack Setup (10 min)

### 2.1 Create channels

In your Slack workspace, create:
- `#sales-leads` — for new lead notifications
- `#errors` — for validation errors

### 2.2 Create a Slack app

1. Go to [api.slack.com/apps](https://api.slack.com/apps) → **Create New App** → **From scratch**
2. Name: `n8n Lead Bot`
3. Pick your workspace

### 2.3 Configure OAuth scopes

1. Sidebar: **OAuth & Permissions**
2. Scroll to **Scopes** → **Bot Token Scopes**
3. Add:
   - `chat:write`
   - `chat:write.public`
4. Click **Install to Workspace**
5. Copy the **Bot User OAuth Token** (starts with `xoxb-`)

### 2.4 Get channel IDs

For each channel:
1. Right-click on channel → **View channel details**
2. Scroll to bottom — copy the **Channel ID** (starts with `C...`)

### 2.5 Invite bot to channels

In both channels:
```
/invite @n8n Lead Bot
```

---

## Step 3: Gmail Setup (5 min)

n8n handles OAuth automatically — just connect when prompted during credential setup.

For self-hosted n8n, you may need to create a Google Cloud OAuth Client ID — see [n8n docs](https://docs.n8n.io/integrations/builtin/credentials/google/oauth-single-service/).

---

## Step 4: Import the Workflow (5 min)

1. Open your n8n instance
2. Click **Workflows** → **Add workflow** → **⋮** → **Import from file**
3. Select `workflows/lead-capture-crm-sync.json`

---

## Step 5: Configure Credentials (10 min)

### 5.1 Airtable

1. Click any Airtable node → **Credential** → **Create new**
2. Type: **Airtable Personal Access Token**
3. Paste your token
4. Save

### 5.2 Gmail

1. Click `Send Welcome Email` → **Credential** → **Create new**
2. Pick **Gmail OAuth2**
3. Click **Sign in with Google** and authorize
4. Save

### 5.3 Slack

1. Click any Slack node → **Credential** → **Create new**
2. Type: **Slack API**
3. Access Token: paste your `xoxb-...` token
4. Save

---

## Step 6: Replace Placeholders (5 min)

Open each node and replace these placeholders with your actual values:

### Airtable nodes (Search, Update, Create)
- **Base** field: replace `YOUR_AIRTABLE_BASE_ID` with your Base ID

### Slack nodes
- `Notify Sales Team` → Channel: `YOUR_SLACK_SALES_CHANNEL_ID`
- `Log Invalid Submission` → Channel: `YOUR_SLACK_ERRORS_CHANNEL_ID`
- `Notify Sales Team` → Text: replace `YOUR_AIRTABLE_BASE_ID` in the CRM link

### Gmail node
- `Send Welcome Email` → Subject: replace `YOUR_COMPANY_NAME` with your company name
- `Send Welcome Email` → Body: replace both `YOUR_COMPANY_NAME` mentions
- Update blog and case-study URLs to your actual URLs

---

## Step 7: Test the Workflow (5 min)

### 7.1 Get the webhook URL

1. Click `Webhook - New Lead`
2. Copy the **Test URL**

### 7.2 Run a test

```powershell
.\test\powershell-tests.ps1
```

Or manually with curl:

```bash
curl -X POST <YOUR_WEBHOOK_URL> \
  -H "Content-Type: application/json" \
  -d @test/sample-payload-valid.json
```

### 7.3 Verify

- ✅ Airtable → new record in `Leads`
- ✅ Gmail inbox → welcome email
- ✅ Slack `#sales-leads` → notification
- ✅ n8n **Executions** tab → green checkmark

### 7.4 Test the error branch

```bash
curl -X POST <YOUR_WEBHOOK_URL> \
  -H "Content-Type: application/json" \
  -d '{"email":"broken"}'
```

Expected:
- ❌ HTTP 400 with error details
- ❌ Slack `#errors` → warning message
- ❌ No Airtable record created

---

## Step 8: Activate the Workflow

1. Toggle the **Active** switch (top-right)
2. The Production URL is now live

---

## Troubleshooting

### "No columns found in Airtable"
→ Your token is missing `schema.bases:read` scope. Recreate the token with all three scopes.

### "Credentials not found"
→ Re-link credentials after import — go to each node and pick the credential from dropdown.

### Slack: "not_in_channel"
→ Bot wasn't invited. Run `/invite @bot_name` in the channel.

### Gmail: "invalid_grant"
→ OAuth expired. Re-authenticate the credential.

### Webhook returns 404
→ Workflow not active. Toggle the Active switch.

### "access to env vars denied"
→ Your n8n plan doesn't allow `$env` references. Replace with hardcoded values directly in nodes.

---

## Security Checklist

- [ ] Webhook URL kept private (or add Header Auth)
- [ ] Airtable token scoped only to the `Leads CRM` base
- [ ] Slack bot token (not user token)
- [ ] Credentials stored in n8n Credentials, never hardcoded
- [ ] No real secrets committed to git

---

## Done! 🎉

Your workflow is now running 24/7, turning leads into CRM records in under 5 seconds.
