# Security Policy

## Supported versions

| Release | Supported |
|---------|-----------|
| Latest tagged release on `main` | Yes |
| Older tags | Best-effort |

## Reporting a vulnerability

**Do not open a public GitHub issue for security problems.**

Email **security@iosmvp.com** (or the address listed on [iosmvp.com](https://iosmvp.com)) with:

- Description of the issue
- Steps to reproduce
- Impact assessment (if known)
- Your GitHub username (optional, for credit)

We aim to acknowledge within **3 business days** and share a remediation timeline when confirmed.

## Scope

**In scope**

- `core/` open-source template: Go Lambda handlers, CDK stack, iOS networking/auth client, `./mvp` scripts
- Accidental secret exposure in committed files

**Out of scope**

- Your deployed AWS account configuration
- Third-party services (Apple, Google, Cognito console settings)
- Proprietary Pro overlay (report via the same email; handled under Pro license terms)

## Safe defaults

- Never commit `.env`, `.mvp/outputs.json`, or real Cognito pool IDs
- Run `./mvp configure-ios` after deploy — do not hand-edit production pool IDs from the AWS Console into git
- Rotate credentials if a pool ID, API URL, or key was committed by mistake
