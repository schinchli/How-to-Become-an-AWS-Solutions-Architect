# How to Become an AWS Solutions Architect: Free Hands-On Labs and Learning Path

**Learn AWS architecture by deploying it.** Four hands-on labs (IAM, S3 and CloudFront, ECS Fargate, serverless), a free six-part SAA-C03 video course, and a guided start with Amazon Bedrock and agentic AI. Every lab has infrastructure as code, a diagram and cleanup steps.

**Jump to:** [SAA-C03 videos](#watch-the-video-series-saa-c03-exam-prep) · [Learning path](#learning-path-watch-then-build) · [Labs](#available-labs) · [Generative AI](#generative-ai-on-aws) · [Agentic AI](#agentic-ai-on-aws-strands-agents-mcp-and-amazon-bedrock-agentcore) · [FAQ](#frequently-asked-questions)

[![AWS](https://img.shields.io/badge/AWS-Solutions%20Architecture-FF9900?logo=amazon-aws)](https://aws.amazon.com/architecture/)
[![Well-Architected](https://img.shields.io/badge/AWS-Well--Architected-blue)](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

---

## Watch the Video Series (SAA-C03 Exam Prep)

Six free sessions, recorded live by AWS User Group Indore. Read the question under each thumbnail. If you cannot answer it in one sentence, that is the video to watch next.

<table>
<tr>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/wkTnMNkhFQc/maxresdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 1: IAM and account security"></a><br><b>Week 1</b> · 74 min<br><b><a href="https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA">▶ IAM and account security</a></b><br>One explicit Deny can sink a request that ten policies allow. Do you know why?</td>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=F8ZDbHkEUS0&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/F8ZDbHkEUS0/maxresdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 2: VPC networking: subnets, NAT and security groups"></a><br><b>Week 2</b> · 66 min<br><b><a href="https://www.youtube.com/watch?v=F8ZDbHkEUS0&list=PLMIo9wW6ySrA">▶ VPC networking: subnets, NAT and security groups</a></b><br>What makes a subnet public? Hint: it is not the name.</td>
</tr>
<tr>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=BxQ3jcuj8RU&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/BxQ3jcuj8RU/maxresdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 3: Transit Gateway, Direct Connect and EC2"></a><br><b>Week 3</b> · 77 min<br><b><a href="https://www.youtube.com/watch?v=BxQ3jcuj8RU&list=PLMIo9wW6ySrA">▶ Transit Gateway, Direct Connect and EC2</a></b><br>Spot, Savings Plans or Reserved: which one is the cheapest right answer?</td>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/1BiA0fMYKN0/maxresdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 4: S3 vs EBS vs EFS storage"></a><br><b>Week 4</b> · 58 min<br><b><a href="https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA">▶ S3 vs EBS vs EFS storage</a></b><br>User uploads, an OS disk, shared files: three needs, three services. Match them.</td>
</tr>
<tr>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/PjY-Js7ByrI/maxresdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 5: Databases: RDS, Aurora, DynamoDB and Multi-AZ"></a><br><b>Week 5</b> · 62 min<br><b><a href="https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA">▶ Databases: RDS, Aurora, DynamoDB and Multi-AZ</a></b><br>Multi-AZ or a read replica? One survives an outage, the other scales reads.</td>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/vgCEvdXQ4ZQ/maxresdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 6: ECS vs EKS vs Fargate and CloudFormation"></a><br><b>Week 6</b> · 55 min<br><b><a href="https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA">▶ ECS vs EKS vs Fargate and CloudFormation</a></b><br>Small team, no Kubernetes experience, needs containers. ECS or EKS?</td>
</tr>
</table>

**Only have a few minutes?** Jump straight to one of these moments:

- [▶ 18:58 in Week 1: implicit deny vs explicit deny](https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA&t=1138s)
- [▶ 21:06 in Week 1: IAM roles and temporary credentials](https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA&t=1266s)
- [▶ 19:00 in Week 4: a live Amazon S3 console demo](https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA&t=1140s)

[▶ Play the whole series on YouTube](https://www.youtube.com/playlist?list=PLMIo9wW6ySrA)

---

## Why This Repository?

This is a hands-on learning path for developers, DevOps engineers, and cloud professionals preparing for the **AWS Solutions Architect Associate** exam or building production-ready AWS skills.

Each lab implements **real-world AWS patterns** aligned with the [AWS Well-Architected Framework](https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html).

---

## Learning Path: Watch, Then Build

Each week of the [AWS Solutions Architect Associate (SAA-C03) exam prep video series](https://www.youtube.com/playlist?list=PLMIo9wW6ySrA) explains the theory; the lab beside it makes you use it.

| Step | Watch | Then build |
|------|-------|-----------|
| 1 | [Week 1: IAM and account security](https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA) | [Lab 1: IAM users, policies and least privilege](Hands%20on%20Labs/Lab-01-IAM-Fundamentals/README.md) |
| 2 | [Week 4: S3, EBS and EFS storage](https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA) | [Lab 2: static website on S3 and CloudFront](Hands%20on%20Labs/Lab-02-S3-CloudFront-Static-Website/README.md) |
| 3 | [Week 2: VPC networking, subnets, NAT and security groups](https://www.youtube.com/watch?v=F8ZDbHkEUS0&list=PLMIo9wW6ySrA), [Week 3: Transit Gateway, Direct Connect and EC2](https://www.youtube.com/watch?v=BxQ3jcuj8RU&list=PLMIo9wW6ySrA) and [Week 6: ECS vs EKS vs Fargate and CloudFormation](https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA) | [Lab 3: WordPress on ECS Fargate](Hands%20on%20Labs/Lab-03-WordPress-ECS/README.md) |
| 4 | [Week 5: RDS, Aurora, DynamoDB and Multi-AZ](https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA) | [Lab 4: serverless CRUD app](Hands%20on%20Labs/Lab-04-KatalystHQ-Serverless-CRUD/README.md) |

The labs run in the order 1 to 4, which is why the weeks are not in number order here. Watching the series straight through from Week 1 to Week 6 first works just as well.

---

## Generative AI on AWS

Solutions architects are now expected to design generative AI workloads too. These three videos take you from "what is Bedrock?" to a working app. The **[Generative AI on AWS section](Generative%20AI%20on%20AWS/README.md)** is the home for this content and grows as new material is added.

<table>
<tr>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=BY4YlxhSKr8"><img src="https://img.youtube.com/vi/BY4YlxhSKr8/maxresdefault.jpg" width="100%" alt="Watch on YouTube: A beginner's guide to Amazon Bedrock, Knowledge Bases, Guardrails and security"></a><br><b><a href="https://www.youtube.com/watch?v=BY4YlxhSKr8">▶ A beginner's guide to Amazon Bedrock, Knowledge Bases, Guardrails and security</a></b><br>50 min · <i>BeSA Cloud Academy</i><br>How do you make a model answer from your documents instead of guessing?</td>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=6GJMoxCP5L4"><img src="https://img.youtube.com/vi/6GJMoxCP5L4/maxresdefault.jpg" width="100%" alt="Watch on YouTube: Workshop: building a content summarizer using Amazon Bedrock"></a><br><b><a href="https://www.youtube.com/watch?v=6GJMoxCP5L4">▶ Workshop: building a content summarizer using Amazon Bedrock</a></b><br>75 min · <i>AI for Bharat, Hack2skill</i><br>Led by Shashank Chinchli. Finish it and you have a working prototype to show.</td>
</tr>
<tr>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=FAgmR9VV0GQ"><img src="https://img.youtube.com/vi/FAgmR9VV0GQ/maxresdefault.jpg" width="100%" alt="Watch on YouTube: Amazon Bedrock for beginners: from first prompt to AI agent"></a><br><b><a href="https://www.youtube.com/watch?v=FAgmR9VV0GQ">▶ Amazon Bedrock for beginners: from first prompt to AI agent</a></b><br>45 min · <i>AWS Developers</i><br>One API call becomes a RAG app, then an agent, in a single sitting.</td>
<td width="50%" valign="middle" align="center"><b><a href="#agentic-ai-on-aws-strands-agents-mcp-and-amazon-bedrock-agentcore">Next: Agentic AI on AWS →</a></b><br>Six videos on Strands Agents, MCP and Amazon Bedrock AgentCore. The first takes 11 minutes.</td>
</tr>
</table>

**[Open the Generative AI on AWS learning path →](Generative%20AI%20on%20AWS/README.md)**

---

## Agentic AI on AWS: Strands Agents, MCP and Amazon Bedrock AgentCore

A chatbot answers. An agent decides what to do next, calls tools and finishes the job. Watch these in order: the first is only 11 minutes long.

<table>
<tr>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=TD2ihEBkdkY"><img src="https://img.youtube.com/vi/TD2ihEBkdkY/maxresdefault.jpg" width="100%" alt="Watch on YouTube: Building intelligent agents with Strands: a hands-on guide"></a><br><b><a href="https://www.youtube.com/watch?v=TD2ihEBkdkY">▶ Building intelligent agents with Strands: a hands-on guide</a></b><br>11 min · <i>AWS Developers</i><br>Start here. The shortest route from nothing to an agent that uses tools.</td>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=CFN8zMaUjls"><img src="https://img.youtube.com/vi/CFN8zMaUjls/maxresdefault.jpg" width="100%" alt="Watch on YouTube: MCP explained: what everyone should know about Model Context Protocol"></a><br><b><a href="https://www.youtube.com/watch?v=CFN8zMaUjls">▶ MCP explained: what everyone should know about Model Context Protocol</a></b><br>30 min · <i>Amazon Web Services</i><br>How does an agent plug into your tools without custom code for each one?</td>
</tr>
<tr>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=usFIb9aEd1U"><img src="https://img.youtube.com/vi/usFIb9aEd1U/maxresdefault.jpg" width="100%" alt="Watch on YouTube: Amazon Bedrock AgentCore: deploy and operate AI agents in minutes"></a><br><b><a href="https://www.youtube.com/watch?v=usFIb9aEd1U">▶ Amazon Bedrock AgentCore: deploy and operate AI agents in minutes</a></b><br>7 min · <i>Amazon Web Services</i><br>Your agent works on your laptop. What does it still need for production?</td>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=N7FGbBq1mI4"><img src="https://img.youtube.com/vi/N7FGbBq1mI4/maxresdefault.jpg" width="100%" alt="Watch on YouTube: Deploy any AI agent to production with Amazon Bedrock AgentCore"></a><br><b><a href="https://www.youtube.com/watch?v=N7FGbBq1mI4">▶ Deploy any AI agent to production with Amazon Bedrock AgentCore</a></b><br>16 min · <i>AWS Developers</i><br>CrewAI, LangChain or Strands: one way to ship them all.</td>
</tr>
<tr>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=j2wYT6jqXZY"><img src="https://img.youtube.com/vi/j2wYT6jqXZY/maxresdefault.jpg" width="100%" alt="Watch on YouTube: Beginner-friendly Amazon Bedrock AgentCore and Strands Agents tutorial"></a><br><b><a href="https://www.youtube.com/watch?v=j2wYT6jqXZY">▶ Beginner-friendly Amazon Bedrock AgentCore and Strands Agents tutorial</a></b><br>44 min · <i>AWS Developers</i><br>Build the agent and deploy it, start to finish.</td>
<td width="50%" valign="top"><a href="https://www.youtube.com/watch?v=wzIQDPFQx30"><img src="https://img.youtube.com/vi/wzIQDPFQx30/maxresdefault.jpg" width="100%" alt="Watch on YouTube: Building your first production-ready AI agent with Amazon Bedrock AgentCore"></a><br><b><a href="https://www.youtube.com/watch?v=wzIQDPFQx30">▶ Building your first production-ready AI agent with Amazon Bedrock AgentCore</a></b><br>61 min · <i>AWS Events</i><br>A customer support agent gains tools, memory, identity and monitoring, one piece at a time.</td>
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

## Learning Approach

- **Deploy real AWS infrastructure**, not simulations, with CloudFormation, Terraform or AWS CDK
- **Watch, then build**: each lab is paired with a video from the SAA-C03 exam prep series
- **Check your work**: every lab ends with commands that prove it works, and exercises to try
- **See it first**: an architecture diagram and console screenshots in every lab
- **Honest about cost and limits**: each lab says what it costs, what it leaves out and how to delete it

---

## Available Labs

| # | Lab | Domain | Services | Duration | Level |
|---|-----|--------|----------|----------|-------|
| 1 | [AWS IAM: users, policies and least privilege](Hands%20on%20Labs/Lab-01-IAM-Fundamentals/README.md) | Identity | IAM, policy simulator | 10 min | Beginner |
| 2 | [Static website on S3 and CloudFront](Hands%20on%20Labs/Lab-02-S3-CloudFront-Static-Website/README.md) | Storage | S3, CloudFront, origin access control | 15 min | Beginner |
| 3 | [WordPress on ECS Fargate](Hands%20on%20Labs/Lab-03-WordPress-ECS/README.md) | Containers | ECS, Fargate, ALB, Secrets Manager | 20 min | Intermediate |
| 4 | [Serverless CRUD app (KatalystHQ)](Hands%20on%20Labs/Lab-04-KatalystHQ-Serverless-CRUD/README.md) | Serverless | CDK, Lambda, API Gateway, DynamoDB, Cognito, Polly, Translate, CloudFront, WAF | 30 min | Intermediate |
| 5 | Securing RDS credentials (coming soon) | Security | KMS, Secrets Manager, RDS, Lambda | 45 min | Intermediate |

See the [AWS hands-on labs index](Hands%20on%20Labs/README.md) for what you build, the tools and what each lab costs.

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

## Learning Resources

### Videos: AWS Solutions Architect Associate (SAA-C03) exam prep series

- [Week 1: AWS IAM and account security explained](https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA)
- [Week 2: AWS VPC networking: subnets, NAT and security groups](https://www.youtube.com/watch?v=F8ZDbHkEUS0&list=PLMIo9wW6ySrA)
- [Week 3: AWS Transit Gateway, Direct Connect and EC2](https://www.youtube.com/watch?v=BxQ3jcuj8RU&list=PLMIo9wW6ySrA)
- [Week 4: AWS S3 vs EBS vs EFS: storage explained](https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA)
- [Week 5: AWS databases: RDS, Aurora, DynamoDB and Multi-AZ](https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA)
- [Week 6: AWS containers: ECS vs EKS vs Fargate, and CloudFormation](https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA)
- [Full playlist](https://www.youtube.com/playlist?list=PLMIo9wW6ySrA)

### Videos: generative and agentic AI on AWS

- [A beginner's guide to Amazon Bedrock, Knowledge Bases, Guardrails and security](https://www.youtube.com/watch?v=BY4YlxhSKr8) (BeSA Cloud Academy)
- [Workshop: building a content summarizer using Amazon Bedrock](https://www.youtube.com/watch?v=6GJMoxCP5L4) (AI for Bharat, Hack2skill)
- [Amazon Bedrock for beginners: from first prompt to AI agent](https://www.youtube.com/watch?v=FAgmR9VV0GQ) (AWS Developers)
- [Building intelligent agents with Strands: a hands-on guide](https://www.youtube.com/watch?v=TD2ihEBkdkY) (AWS Developers)
- [MCP explained: what everyone should know about Model Context Protocol](https://www.youtube.com/watch?v=CFN8zMaUjls) (Amazon Web Services)
- [Amazon Bedrock AgentCore: deploy and operate AI agents in minutes](https://www.youtube.com/watch?v=usFIb9aEd1U) (Amazon Web Services)
- [Deploy any AI agent to production with Amazon Bedrock AgentCore](https://www.youtube.com/watch?v=N7FGbBq1mI4) (AWS Developers)
- [Beginner-friendly Amazon Bedrock AgentCore and Strands Agents tutorial](https://www.youtube.com/watch?v=j2wYT6jqXZY) (AWS Developers)
- [Building your first production-ready AI agent with Amazon Bedrock AgentCore](https://www.youtube.com/watch?v=wzIQDPFQx30) (AWS Events)

### Reading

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

### Does this cover generative AI on AWS?

Yes. The [Generative AI on AWS section](Generative%20AI%20on%20AWS/README.md) covers Amazon Bedrock, Knowledge Bases, Guardrails and a build-along workshop, and it is where new generative AI content is added.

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
