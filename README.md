# Cloud Infrastructure and Services (CIAS)

## Secure Web Application Deployment Using Load Balancing and Auto Scaling

The CIAS project uses the Hotel Management System from the AOOP project as its application. The AWS deployment demonstrates traffic distribution, automatic scaling, and recovery after an app instance fails. The hotel application supports sign-in, bookings, and front-desk operations.

**Last verified status** — The AWS rehearsal was completed and torn down. Terraform reported 37 resources destroyed, its state was empty, and no demo EC2 instances remained. The demo is deployed on demand for rehearsal or review.

## Project materials

| Material | Location |
|---|---|
| Presentation-day instructions | [Step-by-step demo guide](Guides/Demo%20Guide.md) |
| Rehearsal results and remaining evidence | [Rehearsal results](Evidence/Rehearsal%20Results.md) |
| Traffic and scaling test | [k6 load test guide](Load%20Testing/README.md) |
| Original project presentation | [LoadBalancer_AutoScaling_PBL.pptx](Presentation/LoadBalancer_AutoScaling_PBL.pptx) |
| Windows launchers | [Start AWS Hotel Demo](Shortcuts/Start%20AWS%20Hotel%20Demo.lnk) · [Stop AWS Hotel Demo](Shortcuts/Stop%20AWS%20Hotel%20Demo.lnk) |
| Source and infrastructure | [Hotel Management source](../aoop/README.md) · [Terraform deployment guide](../aoop/infra/aws/README.md) |

## Architecture

```text
Presenter's browser
        |
        v
Public Application Load Balancer (AWS Sydney)
        |
        +----> Hotel app on private EC2 instance in Availability Zone A
        |
        +----> Hotel app on private EC2 instance in Availability Zone B
                              |
                    Both instances use one private PostgreSQL demo database
```

- **AWS region** — Asia Pacific (Sydney), `ap-southeast-2`.
- **Networking** — Terraform creates a VPC with public and private subnets in two Availability Zones. The public load balancer accepts requests from the IPv4 address detected at deployment. The private application instances receive application traffic from the load balancer. The stack includes a NAT gateway for outbound access.
- **Traffic and health** — The load balancer forwards to the backend on port 8080. The `/deployment/health` endpoint verifies database connectivity and returns the serving instance's hostname.
- **Scaling and recovery** — The EC2 Auto Scaling group starts at two instances, can grow to three, and uses a CPU target tracking policy. Load balancer health checks allow the group to replace unhealthy targets. The single database and NAT gateway are shared dependencies for this demo.
- **Sessions and data** — Load balancer stickiness keeps a browser session on one target. If that target is replaced, sign in again. Both instances use the same demo database. Teardown removes the temporary accounts and bookings.
- **HTTPS** — The rehearsed AWS deployment uses HTTP with access limited to the deployment IP. The Terraform configuration supports HTTPS with a matching DNS name and an issued ACM certificate in Sydney.

The live Render website is a separate deployment. The Terraform files and backend source stay in the AOOP repository. The shortcuts in this folder and on the desktop point to that repository.
