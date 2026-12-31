# How to Become an AWS Solutions Architect: Free Hands-On Labs and Learning Path

**Learn AWS architecture by deploying it.** Five hands-on labs (IAM, S3 and CloudFront, ECS Fargate, serverless, and one site on EC2, ECS and EKS), a free six-part SAA-C03 video course, and a guided start with Amazon Bedrock and agentic AI. Every lab has infrastructure as code, a diagram and cleanup steps.

**Jump to:** [Learning path](#learning-path-watch-then-build) · [Labs](#available-labs) · [SAA-C03 videos](#watch-the-video-series-saa-c03-exam-prep) · [Generative AI videos](#generative-ai-on-aws) · [Agentic AI videos](#agentic-ai-on-aws-strands-agents-mcp-and-amazon-bedrock-agentcore) · [FAQ](#frequently-asked-questions)

[![AWS](https://img.shields.io/badge/AWS-Solutions%20Architecture-FF9900?logo=amazon-aws)](https://aws.amazon.com/architecture/)
[![Well-Architected](https://img.shields.io/badge/AWS-Well--Architected-blue)](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

---

## Learning Path: Watch, Then Build

New here? Read [how to use this path for the SAA-C03 exam, agentic AI architecture and AWS interviews](https://schinchli.github.io/blog/aws-solutions-architect-learning-path/).

Three parts, in order: learn to architect on AWS, add generative AI, then build agents. Each step pairs a video with something to build.

| Part | You learn to | Video | Build |
|------|--------------|-------|-------|
| [1. Architecting on AWS](#part-1-architecting-on-aws) | Choose and connect the core AWS services | 6 sessions, about 6.5 hours | 5 labs, about 2 hours 15 minutes |
| [2. Generative AI](#part-2-generative-ai-with-amazon-bedrock) | Use foundation models, RAG and guardrails | 3 videos, about 3 hours | A content summarizer |
| [3. Agentic AI](#part-3-agentic-ai) | Build agents and run them in production | 6 videos, about 3 hours | An agent, deployed |

### Part 1: Architecting on AWS

Each week of the [AWS Solutions Architect Associate (SAA-C03) exam prep video series](https://www.youtube.com/playlist?list=PLMIo9wW6ySrA) explains the theory; the lab beside it makes you use it.

| Step | Watch | Then build |
|------|-------|-----------|
| 1 | [Week 1: IAM and account security](https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA) | [Lab 1: IAM users, policies and least privilege](Hands%20on%20Labs/Lab-01-IAM-Fundamentals/README.md) |
| 2 | [Week 4: S3, EBS and EFS storage](https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA) | [Lab 2: static website on S3 and CloudFront](Hands%20on%20Labs/Lab-02-S3-CloudFront-Static-Website/README.md) |
| 3 | [Week 2: VPC networking, subnets, NAT and security groups](https://www.youtube.com/watch?v=F8ZDbHkEUS0&list=PLMIo9wW6ySrA), [Week 3: Transit Gateway, Direct Connect and EC2](https://www.youtube.com/watch?v=BxQ3jcuj8RU&list=PLMIo9wW6ySrA) and [Week 6: ECS vs EKS vs Fargate and CloudFormation](https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA) | [Lab 3: WordPress on ECS Fargate](Hands%20on%20Labs/Lab-03-WordPress-ECS/README.md) |
| 4 | [Week 5: RDS, Aurora, DynamoDB and Multi-AZ](https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA) | [Lab 4: serverless CRUD app](Hands%20on%20Labs/Lab-04-KatalystHQ-Serverless-CRUD/README.md) |
| 5 | [Week 5: RDS, Aurora, DynamoDB and Multi-AZ](https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA) | Lab 5: securing RDS credentials (coming soon) |
| 6 | [Week 6: ECS vs EKS vs Fargate and CloudFormation](https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA) | [Lab 6: WordPress on EC2, ECS Fargate and EKS](Hands%20on%20Labs/Lab-06-WordPress-EC2-ECS-EKS/README.md), with the [EC2 vs ECS vs EKS vs Fargate concept map](Hands%20on%20Labs/Lab-06-WordPress-EC2-ECS-EKS/docs/EC2-VS-ECS-VS-EKS-VS-FARGATE.md) |

The labs run in number order, which is why the weeks are not in number order here. Watching the series straight through from Week 1 to Week 6 first works just as well.

### Part 2: Generative AI with Amazon Bedrock

| Step | Watch | Then build |
|------|-------|-----------|
| 7 | [A beginner's guide to Amazon Bedrock](https://www.youtube.com/watch?v=BY4YlxhSKr8) | Review [Lab 1](Hands%20on%20Labs/Lab-01-IAM-Fundamentals/README.md): IAM policies decide who can call a model |
| 8 | [Workshop: building a content summarizer](https://www.youtube.com/watch?v=6GJMoxCP5L4) | The summarizer, along with the video |
| 9 | [Amazon Bedrock for beginners: from first prompt to AI agent](https://www.youtube.com/watch?v=FAgmR9VV0GQ) | A RAG app, along with the video. [Lab 4](Hands%20on%20Labs/Lab-04-KatalystHQ-Serverless-CRUD/README.md) shows the API and Lambda layer to put in front of it |

More detail: [Generative AI on AWS](Generative%20AI%20on%20AWS/README.md).

### Part 3: Agentic AI

| Step | Watch | Then build |
|------|-------|-----------|
| 10 | [Building intelligent agents with Strands](https://www.youtube.com/watch?v=TD2ihEBkdkY) | Your first agent that uses tools, along with the video |
| 11 | [MCP explained](https://www.youtube.com/watch?v=CFN8zMaUjls) | Nothing yet: this one is the concept behind connecting tools |
| 12 | [AgentCore: deploy and operate agents in minutes](https://www.youtube.com/watch?v=usFIb9aEd1U) and [Deploy any AI agent to production](https://www.youtube.com/watch?v=N7FGbBq1mI4) | Your agent, running on AgentCore |
| 13 | [AgentCore and Strands Agents tutorial](https://www.youtube.com/watch?v=j2wYT6jqXZY), then [Your first production-ready AI agent](https://www.youtube.com/watch?v=wzIQDPFQx30) | A customer support agent with memory, identity and monitoring |

Parts 2 and 3 are built by following the videos in your own AWS account, where Bedrock and AgentCore usage is billed. This repository does not have its own generative AI lab yet.

---

## Available Labs

| # | Lab | Domain | Services | Duration | Level |
|---|-----|--------|----------|----------|-------|
| 1 | [AWS IAM: users, policies and least privilege](Hands%20on%20Labs/Lab-01-IAM-Fundamentals/README.md) | Identity | IAM, policy simulator | 10 min | Beginner |
| 2 | [Static website on S3 and CloudFront](Hands%20on%20Labs/Lab-02-S3-CloudFront-Static-Website/README.md) | Storage | S3, CloudFront, origin access control | 15 min | Beginner |
| 3 | [WordPress on ECS Fargate](Hands%20on%20Labs/Lab-03-WordPress-ECS/README.md) | Containers | ECS, Fargate, ALB, Secrets Manager | 20 min | Intermediate |
| 4 | [Serverless CRUD app (KatalystHQ)](Hands%20on%20Labs/Lab-04-KatalystHQ-Serverless-CRUD/README.md) | Serverless | CDK, Lambda, API Gateway, DynamoDB, Cognito, Polly, Translate, CloudFront, WAF | 30 min | Intermediate |
| 5 | Securing RDS credentials (coming soon) | Security | KMS, Secrets Manager, RDS, Lambda | 45 min | Intermediate |
| 6 | [WordPress three ways: EC2, ECS Fargate and EKS](Hands%20on%20Labs/Lab-06-WordPress-EC2-ECS-EKS/README.md) | Compute, containers | EC2, ECS, Fargate, EKS, RDS, EFS, CloudFront, Terraform | 60 min | Advanced |

**Choosing between them?** [EC2 vs ECS vs EKS vs Fargate](Hands%20on%20Labs/Lab-06-WordPress-EC2-ECS-EKS/docs/EC2-VS-ECS-VS-EKS-VS-FARGATE.md) maps every concept side by side, with diagrams and a decision tree.

See the [AWS hands-on labs index](Hands%20on%20Labs/README.md) for what you build, the tools and what each lab costs.

---

## Why This Repository?

This is a hands-on learning path for developers, DevOps engineers, and cloud professionals preparing for the **AWS Solutions Architect Associate** exam or building production-ready AWS skills.

Each lab implements **real-world AWS patterns** aligned with the [AWS Well-Architected Framework](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html).

---

## Learning Approach

- **Deploy real AWS infrastructure**, not simulations, with CloudFormation, Terraform or AWS CDK
- **Watch, then build**: each lab is paired with a video from the SAA-C03 exam prep series
- **Check your work**: every lab ends with commands that prove it works, and exercises to try
- **See it first**: an architecture diagram and console screenshots in every lab
- **Honest about cost and limits**: each lab says what it costs, what it leaves out and how to delete it

---

## Videos

Every title and thumbnail opens the video. The small black images are handwritten notes from the session: click one to jump to the moment it was drawn.

### Watch the Video Series (SAA-C03 Exam Prep)

Six free sessions, recorded live by AWS User Group Indore. Read the question beside each thumbnail. If you cannot answer it in one sentence, that is the video to watch next.

<table>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/wkTnMNkhFQc/mqdefault.jpg" width="150" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 1: IAM and account security"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA">Week 1: IAM and account security</a></b> · 74 min<br>One explicit Deny can sink a request that ten policies allow. Do you know why?<br><a href="https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA&t=960s"><img src="images/notes/iam-least-privilege-matrix.jpg" width="110" alt="Handwritten note at 16:00: Least privilege" title="16:00 Least privilege"></a> <a href="https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA&t=1200s"><img src="images/notes/iam-implicit-vs-explicit-deny.jpg" width="110" alt="Handwritten note at 20:00: Implicit vs explicit deny" title="20:00 Implicit vs explicit deny"></a> <a href="https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA&t=3240s"><img src="images/notes/aws-organizations-scp.jpg" width="110" alt="Handwritten note at 54:00: Organizations and SCPs" title="54:00 Organizations and SCPs"></a></td>
</tr>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=F8ZDbHkEUS0&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/F8ZDbHkEUS0/mqdefault.jpg" width="150" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 2: VPC networking: subnets, NAT and security groups"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=F8ZDbHkEUS0&list=PLMIo9wW6ySrA">Week 2: VPC networking: subnets, NAT and security groups</a></b> · 66 min<br>What makes a subnet public? Hint: it is not the name.<br><a href="https://www.youtube.com/watch?v=F8ZDbHkEUS0&list=PLMIo9wW6ySrA&t=1020s"><img src="images/notes/vpc-public-and-private-subnets.jpg" width="110" alt="Handwritten note at 17:00: Public and private subnets" title="17:00 Public and private subnets"></a> <a href="https://www.youtube.com/watch?v=F8ZDbHkEUS0&list=PLMIo9wW6ySrA&t=1620s"><img src="images/notes/security-group-vs-nacl.jpg" width="110" alt="Handwritten note at 27:00: Security group vs NACL" title="27:00 Security group vs NACL"></a> <a href="https://www.youtube.com/watch?v=F8ZDbHkEUS0&list=PLMIo9wW6ySrA&t=1920s"><img src="images/notes/cidr-block-sizes.jpg" width="110" alt="Handwritten note at 32:00: CIDR block sizes" title="32:00 CIDR block sizes"></a></td>
</tr>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=BxQ3jcuj8RU&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/BxQ3jcuj8RU/mqdefault.jpg" width="150" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 3: Transit Gateway, Direct Connect and EC2"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=BxQ3jcuj8RU&list=PLMIo9wW6ySrA">Week 3: Transit Gateway, Direct Connect and EC2</a></b> · 77 min<br>Spot, Savings Plans or Reserved: which one is the cheapest right answer?<br><a href="https://www.youtube.com/watch?v=BxQ3jcuj8RU&list=PLMIo9wW6ySrA&t=1020s"><img src="images/notes/transit-gateway-hub.jpg" width="110" alt="Handwritten note at 17:00: Transit Gateway" title="17:00 Transit Gateway"></a> <a href="https://www.youtube.com/watch?v=BxQ3jcuj8RU&list=PLMIo9wW6ySrA&t=2040s"><img src="images/notes/ec2-scale-out-load-balancer.jpg" width="110" alt="Handwritten note at 34:00: Scaling out EC2" title="34:00 Scaling out EC2"></a> <a href="https://www.youtube.com/watch?v=BxQ3jcuj8RU&list=PLMIo9wW6ySrA&t=2880s"><img src="images/notes/ec2-on-demand-spot-savings-plans.jpg" width="110" alt="Handwritten note at 48:00: EC2 pricing options" title="48:00 EC2 pricing options"></a></td>
</tr>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/1BiA0fMYKN0/mqdefault.jpg" width="150" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 4: S3 vs EBS vs EFS storage"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA">Week 4: S3 vs EBS vs EFS storage</a></b> · 58 min<br>User uploads, an OS disk, shared files: three needs, three services. Match them.<br><a href="https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA&t=2460s"><img src="images/notes/s3-event-notifications.jpg" width="110" alt="Handwritten note at 41:00: S3 events" title="41:00 S3 events"></a> <a href="https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA&t=2880s"><img src="images/notes/s3-storage-classes.jpg" width="110" alt="Handwritten note at 48:00: S3 storage classes" title="48:00 S3 storage classes"></a> <a href="https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA&t=3480s"><img src="images/notes/ebs-vs-efs-vs-s3.jpg" width="110" alt="Handwritten note at 58:00: EBS vs EFS vs S3" title="58:00 EBS vs EFS vs S3"></a></td>
</tr>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/PjY-Js7ByrI/mqdefault.jpg" width="150" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 5: Databases: RDS, Aurora, DynamoDB and Multi-AZ"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA">Week 5: Databases: RDS, Aurora, DynamoDB and Multi-AZ</a></b> · 62 min<br>Multi-AZ or a read replica? One survives an outage, the other scales reads.<br><a href="https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA&t=420s"><img src="images/notes/relational-vs-nosql-databases.jpg" width="110" alt="Handwritten note at 7:00: Relational vs NoSQL" title="7:00 Relational vs NoSQL"></a> <a href="https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA&t=660s"><img src="images/notes/graph-and-time-series-databases.jpg" width="110" alt="Handwritten note at 11:00: Graph and time series" title="11:00 Graph and time series"></a> <a href="https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA&t=2400s"><img src="images/notes/read-replicas-vs-bigger-instance.jpg" width="110" alt="Handwritten note at 40:00: Read replicas" title="40:00 Read replicas"></a></td>
</tr>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/vgCEvdXQ4ZQ/mqdefault.jpg" width="150" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 6: ECS vs EKS vs Fargate and CloudFormation"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA">Week 6: ECS vs EKS vs Fargate and CloudFormation</a></b> · 55 min<br>Small team, no Kubernetes experience, needs containers. ECS or EKS?<br><a href="https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA&t=360s"><img src="images/notes/cloudformation-template.jpg" width="110" alt="Handwritten note at 6:00: CloudFormation templates" title="6:00 CloudFormation templates"></a> <a href="https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA&t=1860s"><img src="images/notes/monolith-to-microservices.jpg" width="110" alt="Handwritten note at 31:00: Monolith to microservices" title="31:00 Monolith to microservices"></a> <a href="https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA&t=2400s"><img src="images/notes/ecr-ecs-eks-fargate.jpg" width="110" alt="Handwritten note at 40:00: ECR, ECS, EKS, Fargate" title="40:00 ECR, ECS, EKS, Fargate"></a></td>
</tr>
</table>

**Only have a few minutes?** Jump straight to one of these moments:

- [▶ 18:58 in Week 1: implicit deny vs explicit deny](https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA&t=1138s)
- [▶ 21:06 in Week 1: IAM roles and temporary credentials](https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA&t=1266s)
- [▶ 19:00 in Week 4: a live Amazon S3 console demo](https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA&t=1140s)

[▶ Play the whole series on YouTube](https://www.youtube.com/playlist?list=PLMIo9wW6ySrA)

### Generative AI on AWS

Solutions architects are now expected to design generative AI workloads too. These three videos take you from "what is Bedrock?" to a working app. The **[Generative AI on AWS section](Generative%20AI%20on%20AWS/README.md)** is the home for this content and grows as new material is added.

<table>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=BY4YlxhSKr8"><img src="https://img.youtube.com/vi/BY4YlxhSKr8/mqdefault.jpg" width="150" alt="Watch on YouTube: A beginner's guide to Amazon Bedrock, Knowledge Bases, Guardrails and security"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=BY4YlxhSKr8">A beginner's guide to Amazon Bedrock, Knowledge Bases, Guardrails and security</a></b> · 50 min · <i>BeSA Cloud Academy</i><br>How do you make a model answer from your documents instead of guessing?<br><a href="https://www.youtube.com/watch?v=BY4YlxhSKr8&t=300s"><img src="images/notes/bedrock-agents-insurance-example.jpg" width="110" alt="Handwritten note at 5:00: Agents: insurance example" title="5:00 Agents: insurance example"></a> <a href="https://www.youtube.com/watch?v=BY4YlxhSKr8&t=1380s"><img src="images/notes/rag-request-flow.jpg" width="110" alt="Handwritten note at 23:00: How RAG works" title="23:00 How RAG works"></a> <a href="https://www.youtube.com/watch?v=BY4YlxhSKr8&t=1680s"><img src="images/notes/knowledge-base-chunking-embeddings.jpg" width="110" alt="Handwritten note at 28:00: Chunking and embeddings" title="28:00 Chunking and embeddings"></a></td>
</tr>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=6GJMoxCP5L4"><img src="https://img.youtube.com/vi/6GJMoxCP5L4/mqdefault.jpg" width="150" alt="Watch on YouTube: Workshop: building a content summarizer using Amazon Bedrock"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=6GJMoxCP5L4">Workshop: building a content summarizer using Amazon Bedrock</a></b> · 75 min · <i>AI for Bharat, Hack2skill</i><br>Led by Shashank Chinchli. Finish it and you have a working prototype to show.<br><a href="https://www.youtube.com/watch?v=6GJMoxCP5L4&t=840s"><img src="images/notes/bedrock-one-api-many-models.jpg" width="110" alt="Handwritten note at 14:00: One API, many models" title="14:00 One API, many models"></a> <a href="https://www.youtube.com/watch?v=6GJMoxCP5L4&t=1800s"><img src="images/notes/rag-restaurant-example.jpg" width="110" alt="Handwritten note at 30:00: RAG: restaurant example" title="30:00 RAG: restaurant example"></a> <a href="https://www.youtube.com/watch?v=6GJMoxCP5L4&t=2040s"><img src="images/notes/managed-rag-knowledge-bases.jpg" width="110" alt="Handwritten note at 34:00: Managed RAG" title="34:00 Managed RAG"></a></td>
</tr>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=FAgmR9VV0GQ"><img src="https://img.youtube.com/vi/FAgmR9VV0GQ/mqdefault.jpg" width="150" alt="Watch on YouTube: Amazon Bedrock for beginners: from first prompt to AI agent"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=FAgmR9VV0GQ">Amazon Bedrock for beginners: from first prompt to AI agent</a></b> · 45 min · <i>AWS Developers</i><br>One API call becomes a RAG app, then an agent, in a single sitting.</td>
</tr>
</table>

**[Open the Generative AI on AWS learning path →](Generative%20AI%20on%20AWS/README.md)**

### Agentic AI on AWS: Strands Agents, MCP and Amazon Bedrock AgentCore

A chatbot answers. An agent decides what to do next, calls tools and finishes the job. Watch these in order: the first is only 11 minutes long.

<table>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=TD2ihEBkdkY"><img src="https://img.youtube.com/vi/TD2ihEBkdkY/mqdefault.jpg" width="150" alt="Watch on YouTube: Building intelligent agents with Strands: a hands-on guide"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=TD2ihEBkdkY">Building intelligent agents with Strands: a hands-on guide</a></b> · 11 min · <i>AWS Developers</i><br>Start here. The shortest route from nothing to an agent that uses tools.</td>
</tr>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=CFN8zMaUjls"><img src="https://img.youtube.com/vi/CFN8zMaUjls/mqdefault.jpg" width="150" alt="Watch on YouTube: MCP explained: what everyone should know about Model Context Protocol"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=CFN8zMaUjls">MCP explained: what everyone should know about Model Context Protocol</a></b> · 30 min · <i>Amazon Web Services</i><br>How does an agent plug into your tools without custom code for each one?</td>
</tr>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=usFIb9aEd1U"><img src="https://img.youtube.com/vi/usFIb9aEd1U/mqdefault.jpg" width="150" alt="Watch on YouTube: Amazon Bedrock AgentCore: deploy and operate AI agents in minutes"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=usFIb9aEd1U">Amazon Bedrock AgentCore: deploy and operate AI agents in minutes</a></b> · 7 min · <i>Amazon Web Services</i><br>Your agent works on your laptop. What does it still need for production?</td>
</tr>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=N7FGbBq1mI4"><img src="https://img.youtube.com/vi/N7FGbBq1mI4/mqdefault.jpg" width="150" alt="Watch on YouTube: Deploy any AI agent to production with Amazon Bedrock AgentCore"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=N7FGbBq1mI4">Deploy any AI agent to production with Amazon Bedrock AgentCore</a></b> · 16 min · <i>AWS Developers</i><br>CrewAI, LangChain or Strands: one way to ship them all.</td>
</tr>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=j2wYT6jqXZY"><img src="https://img.youtube.com/vi/j2wYT6jqXZY/mqdefault.jpg" width="150" alt="Watch on YouTube: Beginner-friendly Amazon Bedrock AgentCore and Strands Agents tutorial"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=j2wYT6jqXZY">Beginner-friendly Amazon Bedrock AgentCore and Strands Agents tutorial</a></b> · 44 min · <i>AWS Developers</i><br>Build the agent and deploy it, start to finish.</td>
</tr>
<tr>
<td width="160"><a href="https://www.youtube.com/watch?v=wzIQDPFQx30"><img src="https://img.youtube.com/vi/wzIQDPFQx30/mqdefault.jpg" width="150" alt="Watch on YouTube: Building your first production-ready AI agent with Amazon Bedrock AgentCore"></a></td>
<td><b><a href="https://www.youtube.com/watch?v=wzIQDPFQx30">Building your first production-ready AI agent with Amazon Bedrock AgentCore</a></b> · 61 min · <i>AWS Events</i><br>A customer support agent gains tools, memory, identity and monitoring, one piece at a time.</td>
</tr>
</table>

**Which AWS building block solves which problem?**

| Your question | AWS building block |
|---|---|
| How do I write the agent? | [Strands Agents](https://strandsagents.com/), an open source toolkit |
| Where does it run? | [AgentCore Runtime](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/agents-tools-runtime.html), serverless hosting for agents and tools |
| How does it reach my tools and APIs? | [AgentCore Gateway](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/gateway.html), one secure entry point |
| How does it remember the last conversation? | [AgentCore Memory](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/memory.html), short-term and long-term |
| Who is it allowed to act for? | [AgentCore Identity](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/identity.html), access and credentials for agents |
| What did it do, and why? | [AgentCore Observability](https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/observability.html), traces, metrics and audit logs |
| How does it answer from my documents? | [Bedrock Knowledge Bases](https://docs.aws.amazon.com/bedrock/latest/userguide/knowledge-base.html), retrieval augmented generation (RAG) |
| How do I block harmful content? | [Bedrock Guardrails](https://docs.aws.amazon.com/bedrock/latest/userguide/guardrails.html), filters on what goes in and out |

---

## Quick Start

```bash
# Clone the repository
git clone https://github.com/schinchli/How-to-Become-an-AWS-Solutions-Architect.git

# Navigate to a lab
cd "How-to-Become-an-AWS-Solutions-Architect/Hands on Labs/Lab-01-IAM-Fundamentals"

# Follow the README for step-by-step instructions
```

---

## Who This Is For

| Role | What You'll Gain |
|------|------------------|
| **AWS Certification Candidates** | Hands-on prep for Solutions Architect Associate |
| **Cloud Engineers** | Production-ready deployment patterns |
| **DevOps Professionals** | Infrastructure automation and security practices |
| **Developers** | Understanding of AWS services and architecture |

---

## Prerequisites

- AWS CLI installed and configured (`aws --version`)
- AWS account with appropriate permissions
- Basic command line knowledge
- Git for cloning repositories

---

## Security Standards

All labs follow strict security practices:

- No hardcoded credentials: passwords are generated in AWS Secrets Manager
- Least-privilege IAM policies and private S3 buckets
- Account numbers in screenshots and templates are placeholders
- Where a lab takes a shortcut (Lab 3 serves plain HTTP, for example) its README says so and names the fix
- Cleanup scripts to avoid unexpected charges

---

## AWS References

| Resource | Type |
|----------|------|
| [AWS Architecture Center](https://aws.amazon.com/architecture/) | Documentation |
| [Well-Architected Framework](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html) | Documentation |
| [AWS Security Best Practices](https://docs.aws.amazon.com/whitepapers/latest/aws-security-best-practices/welcome.html) | Whitepaper |
| [AWS Solutions Library](https://aws.amazon.com/solutions/) | Solutions |

---

## Recommended Reading

- **Exam Prep:** [How to Prepare for AWS Certified Machine Learning Engineer - Associate?](https://builder.aws.com/content/2nrxvbk0uXPUOUbL75mi5PX0mKn/how-to-prepare-for-aws-certified-machine-learning-engineer-associate)
- **Security:** [How to Use AWS Security Agent for Automated Vulnerability Detection and Remediation?](https://aws.plainenglish.io/how-to-use-aws-security-agent-for-automated-vulnerability-detection-and-remediation-cfdaef9af5b8)

---

## Frequently Asked Questions

### How do I become an AWS Solutions Architect?

Learn the core services (IAM, networking, compute, storage, databases), build with them until the trade-offs are familiar, then take the AWS Certified Solutions Architect - Associate exam (SAA-C03). The learning path above follows that order: watch a topic, then deploy it.

### Are these AWS labs free?

The labs and videos are free. Lab 1 costs nothing to run. Labs 2 to 4 create resources that cost a few cents an hour, and each has a cleanup script.

### Do I need experience to start?

You need an AWS account, the AWS CLI and basic command-line skills. Start with Lab 1.

### Is this enough to pass the SAA-C03 exam?

No single resource is. Use the labs for hands-on practice beside the video series and the official exam guide.

### Where should I start with generative and agentic AI on AWS?

Learn Amazon Bedrock first: models, Knowledge Bases and Guardrails. Then build a small agent with Strands Agents and deploy it with Amazon Bedrock AgentCore. The [videos above](#agentic-ai-on-aws-strands-agents-mcp-and-amazon-bedrock-agentcore) follow that order.

### Where can I find an AWS mentor?

The author offers [1:1 mentoring on Topmate](https://topmate.io/heyshashank) for certification plans, architecture reviews and career moves into cloud.

---

## Contributing

Found an issue or want to improve a lab?

1. Fork the repository
2. Create a feature branch
3. Follow existing documentation patterns
4. Ensure no sensitive data is committed
5. Submit a pull request

---

## License

[MIT License](LICENSE): free for learning and commercial use.

---

## Author and AWS Mentoring

If this repo helped you and you'd like deeper guidance or hands-on support, feel free to reach out for [1:1 mentoring on Topmate](https://topmate.io/heyshashank). You can also explore my [Credly badges](https://www.credly.com/users/shashank-chinchli/badges) and connect with me on [LinkedIn](https://www.linkedin.com/in/shashankk/).

**Shashank Chinchli** — ex-AWS Solutions Architect & Golden Jacket Holder

[![GitHub](https://img.shields.io/badge/GitHub-schinchli-black?logo=github)](https://github.com/schinchli)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-shashankk-blue?logo=linkedin)](https://www.linkedin.com/in/shashankk/)
[![Credly](https://img.shields.io/badge/Credly-Badges-orange?logo=credly)](https://www.credly.com/users/shashank-chinchli/badges)
[![Topmate](https://img.shields.io/badge/Topmate-1:1_Mentoring-blueviolet)](https://topmate.io/heyshashank)

---

**Build real AWS skills. Think like a Solutions Architect. Engineer like it runs in production.** Star this repository for upcoming AWS labs.
