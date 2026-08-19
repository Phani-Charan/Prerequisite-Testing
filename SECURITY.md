# Security Policy

## Supported Versions

Only the latest state of the repository on the primary branch is actively maintained and supported.

| Version | Supported          |
| :------ | :----------------- |
| 1.x     | :white_check_mark: |
| < 1.0   | :x:                |

## Reporting a Vulnerability

We take the security of our laboratory and automated workflows seriously. If you identify a security vulnerability, credential leak, or insecure automation pattern:

1. **Do not open a public issue.**
2. Report the vulnerability privately to repository maintainers via GitHub Private Vulnerability Reporting or by contacting the maintainer directly.
3. Provide detailed steps to reproduce the issue, including environment details and potential impact.

## Repository Security Standards

This repository adheres to the following security baselines:
- **Zero Secrets Policy:** No API keys, credentials, private SSH keys, or access tokens may be committed.
- **Automated Scanning:** Every pull request and push is scanned using automated secret detection (`gitleaks`).
- **Dependency Auditing:** Automated dependency versioning is managed via Dependabot.
- **Branch Protection:** Production branches require pull request reviews and status checks prior to merging.
