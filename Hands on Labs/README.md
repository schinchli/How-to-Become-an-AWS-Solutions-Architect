# AWS Hands-On Labs for Solutions Architects

Four AWS labs you deploy in your own account, check with real commands and delete when you finish. Each has a CloudFormation template or CDK app, an architecture diagram, console screenshots, exercises and a cleanup script. All four were deployed, tested and torn down in December 2026.

---

**Watch before you build:** each lab page opens with its matching video. The [full SAA-C03 video series](../README.md#watch-the-video-series-saa-c03-exam-prep), [Generative AI](../Generative%20AI%20on%20AWS/README.md) and [Agentic AI](../README.md#agentic-ai-on-aws-strands-agents-mcp-and-amazon-bedrock-agentcore) videos are one click away.

---

## Available Labs

| # | Lab | You build | Tools | Time | Level |
|---|-----|-----------|-------|------|-------|
| 1 | [AWS IAM: users, policies and least privilege](Lab-01-IAM-Fundamentals/README.md) | Five IAM users and a permission matrix you verify with the policy simulator | CloudFormation, Terraform | 10 min | Beginner |
| 2 | [Static website on S3 and CloudFront](Lab-02-S3-CloudFront-Static-Website/README.md) | A private bucket served over HTTPS through origin access control | CloudFormation, Terraform | 15 min | Beginner |
| 3 | [WordPress on ECS Fargate](Lab-03-WordPress-ECS/README.md) | WordPress and MySQL containers behind a load balancer, password in Secrets Manager | CloudFormation | 20 min | Intermediate |
| 4 | [Serverless CRUD app (KatalystHQ)](Lab-04-KatalystHQ-Serverless-CRUD/README.md) | React, Cognito, API Gateway, Lambda, DynamoDB, Polly and Translate | AWS CDK | 30 min | Intermediate |

Every lab ends with a cleanup command. Run it: Labs 2, 3 and 4 create resources that cost money while they exist.

---

## Learning Path: Watch, Then Build

Each week of the [AWS Solutions Architect Associate (SAA-C03) exam prep video series](https://www.youtube.com/playlist?list=PLMIo9wW6ySrA) explains the theory; the lab beside it makes you use it.

| Step | Watch | Then build |
|------|-------|-----------|
| 1 | [Week 1: IAM and account security](https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA) | [Lab 1: IAM users, policies and least privilege](Lab-01-IAM-Fundamentals/README.md) |
| 2 | [Week 4: S3, EBS and EFS storage](https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA) | [Lab 2: static website on S3 and CloudFront](Lab-02-S3-CloudFront-Static-Website/README.md) |
| 3 | [Week 2: VPC networking, subnets, NAT and security groups](https://www.youtube.com/watch?v=F8ZDbHkEUS0&list=PLMIo9wW6ySrA), [Week 3: Transit Gateway, Direct Connect and EC2](https://www.youtube.com/watch?v=BxQ3jcuj8RU&list=PLMIo9wW6ySrA) and [Week 6: ECS vs EKS vs Fargate and CloudFormation](https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA) | [Lab 3: WordPress on ECS Fargate](Lab-03-WordPress-ECS/README.md) |
| 4 | [Week 5: RDS, Aurora, DynamoDB and Multi-AZ](https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA) | [Lab 4: serverless CRUD app](Lab-04-KatalystHQ-Serverless-CRUD/README.md) |

The labs run in the order 1 to 4, which is why the weeks are not in number order here. Watching the series straight through from Week 1 to Week 6 first works just as well.

---

## Prerequisites

- AWS Account
- AWS CLI configured
- Basic command line knowledge
- Text editor or IDE

---

## Cost Estimates

| Lab | What it costs |
|-----|---------------|
| Lab 1 | Free |
| Lab 2 | About $0.02 to $0.05 a month for a low-traffic site |
| Lab 3 | About 5 US cents an hour while it runs, which is about $36 a month if you forget to delete it |
| Lab 4 | A few cents for an hour of testing, or about $7 a month for the web ACL if left running |

**Note:** Every lab ends with cleanup steps. Run them to avoid ongoing charges.

---

## Support

- **Issues:** Open a GitHub issue
- **Documentation:** Each lab has comprehensive README
- **AWS Docs:** [aws.amazon.com/documentation](https://aws.amazon.com/documentation/)

---

[← Back to Main Repository](../README.md)

---

Created by **[Shashank Chinchli](https://www.linkedin.com/in/shashankk/)** ([GitHub: schinchli](https://github.com/schinchli)), an AWS Solutions Architect and Golden Jacket Holder. Want guidance? Book [1:1 mentoring on Topmate](https://topmate.io/heyshashank).
