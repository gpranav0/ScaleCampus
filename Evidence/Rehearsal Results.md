# AWS rehearsal results

| Check | Observed result |
|---|---|
| Terraform preview | 37 resources to add, none to change or destroy on the initial plan. |
| Initial deployment | The first Auto Scaling attempt failed while AWS was setting up its service-linked role. A fresh plan replaced the empty Auto Scaling group and completed deployment. |
| Website through the load balancer | The sign-in page returned HTTP 200 with the title **Sign in \| Hotel Management**. |
| Application and health | Two EC2 targets reported **Healthy**. The sign-in bootstrap returned a session CSRF token and indicated first-time setup was required. |
| Traffic distribution | Sixteen independent requests to `/deployment/health` reached two distinct app hostnames, with eight responses from each. |
| Teardown | Terraform destroyed all 37 resources. The state list was empty and the AWS check found zero remaining demo EC2 instances. |

This is a written record of the completed rehearsal. The old AWS URL was retired during teardown.

## Evidence to collect at the next rehearsal

- Screenshot the two healthy targets and the request counts.
- Record a signed-in booking flow if it is part of the review. The initial rehearsal verified the setup screen and backend response.
- Capture scale-out and scale-in, including instance count and response time under load.
- Terminate a demo instance and record rerouting and replacement time.
- Record the AWS demo cost once usage appears in Billing.
- If HTTPS is part of the live review, capture the HTTPS setup and a successful request through the certificate-backed hostname.
