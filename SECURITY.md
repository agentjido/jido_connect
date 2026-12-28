# Security Policy

## Supported Versions

Jido Connect is not yet published on Hex. Security fixes go to these
compatibility branches, as described in
[Branch support](https://github.com/agentjido/jido_connect/blob/main/docs/releases/branch_support.md):

| Branch | Jido line | Security fixes |
| --- | --- | --- |
| `main` | Jido v3 | Yes |
| `v2.x` | Jido v2 | Yes, until an end date is announced |
| `release/2.0`, `release/3.0` | Historical | No |

Published security advisories identify the affected branches or versions and
the revision that contains the fix. See the list of
[published security advisories](https://github.com/agentjido/jido_connect/security/advisories).

## Report a Vulnerability

Report a suspected vulnerability with
[GitHub private vulnerability reporting](https://github.com/agentjido/jido_connect/security/advisories/new).

Do not report a vulnerability in a public issue, discussion, or pull request.

Include this information when possible:

- A clear description of the vulnerability
- The affected branch, revision, and connector packages
- Reproduction steps or a proof of concept
- The affected files or functions
- The possible confidentiality, integrity, or availability impact
- Known workarounds or a proposed fix
- Whether you shared the information with another party
- Whether you want public credit

Do not include real access tokens, refresh tokens, API keys, client secrets,
webhook signing secrets, private keys, credential lease fields, or user data.

## What to Expect

We aim to acknowledge a report within two business days. We will assess its
scope and severity, keep the reporter informed of important changes, and
develop and test a fix in private.

We use coordinated vulnerability disclosure. We will agree on a public
disclosure date with the reporter and other coordinators. The date can depend
on severity, active exploitation, fix complexity, and downstream risk.

For vulnerabilities in Jido Connect packages, we can coordinate CVE assignment
and publication with the Erlang Ecosystem Foundation CVE Numbering Authority.

We will give public credit when the reporter requests it.

## Research Guidelines

Make a good-faith effort to:

- Avoid privacy violations
- Avoid service disruption or data destruction
- Access only the data that is necessary to demonstrate the vulnerability
- Use your own test accounts with the connected services
- Keep vulnerability details private during the coordinated disclosure

We will not start legal action for good-faith security research that follows
this policy.

This project does not operate a bug bounty program or promise payment for
reports.
