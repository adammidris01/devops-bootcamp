# CI/CD 3 - GitHub Secrets & Variables

## 1. What are GitHub Secrets?
GitHub Secrets are encrypted values used to store sensitive
information required by workflows.

Examples:
- API tokens
- Passwords
- Access keys

Secrets should not be hardcoded into workflow files.

## 2. What are GitHub Variables?
GitHub Variables store configuration values that are not sensitive.

Examples:
- Application URL
- Environment name
- Configuration settings

## 3. Secrets vs Variables

Secrets:
- Used for sensitive information.
- Encrypted by GitHub.
- Values are not displayed when listed.

Variables:
- Used for non-sensitive configuration.
- Can be viewed in repository settings.

## 4. Using GitHub CLI

Set a secret:

gh secret set SHIPIT_TOKEN --repo USER/REPO

List secrets:

gh secret list --repo USER/REPO

Set a variable:

gh variable set BOARD_URL --body "https://board.infratify.com" --repo USER/REPO

List variables:

gh variable list --repo USER/REPO

## 5. Why Use Secrets and Variables?
- Avoid exposing credentials in source code.
- Keep configuration separate from application code.
- Make workflows easier to maintain.

## Key Takeaway
Use GitHub Secrets for sensitive information
and GitHub Variables for non-sensitive configuration.
