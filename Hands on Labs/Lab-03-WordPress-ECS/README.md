# Deploy WordPress on AWS ECS Fargate: Hands-On Lab with CloudFormation

[![AWS](https://img.shields.io/badge/AWS-Containers-FF9900?logo=amazon-aws)](https://aws.amazon.com/ecs/)
[![ECS](https://img.shields.io/badge/Service-ECS%20Fargate-blue)](https://aws.amazon.com/fargate/)
[![ALB](https://img.shields.io/badge/Service-Application%20Load%20Balancer-green)](https://aws.amazon.com/elasticloadbalancing/)
![Difficulty](https://img.shields.io/badge/Difficulty-Intermediate-yellow)
![Duration](https://img.shields.io/badge/Duration-20%20mins-lightgrey)

> **Architecting on AWS** - Hands-on Lab Series
> **Level:** Intermediate | **Time:** 20 minutes | **Cost:** about 5 US cents an hour while it runs. Delete it when you finish.

Run WordPress in containers on AWS without managing a single server. In this hands-on lab you deploy WordPress and MySQL as one Amazon ECS task on AWS Fargate, put an Application Load Balancer in front of it, and keep the database password in AWS Secrets Manager. One CloudFormation template builds all of it in about five minutes.

**What you will learn**

- How an ECS **cluster**, **task definition**, **task** and **service** relate to each other
- What Fargate takes off your hands, and what the `awsvpc` network mode gives each task
- Why a Fargate target group uses target type `ip`
- How two security groups let the internet reach the load balancer but never the container
- How ECS injects a Secrets Manager secret into a container, and which IAM role does the reading

**Learning path: Part 1, step 3 of 6** ([see the whole path](../../README.md#learning-path-watch-then-build))

| Before this lab | Watch first | After this lab |
|---|---|---|
| [Lab 2: S3 and CloudFront](../Lab-02-S3-CloudFront-Static-Website/README.md) | [Week 6: ECS vs EKS vs Fargate and CloudFormation](https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA) | [Lab 4: serverless app](../Lab-04-KatalystHQ-Serverless-CRUD/README.md) |


---

## Watch the Video Series (SAA-C03 Exam Prep)

<p align="center"><a href="https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/vgCEvdXQ4ZQ/maxresdefault.jpg" width="320" height="180" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 6: ECS vs EKS vs Fargate and CloudFormation"></a><br><b>Watch before this lab: <a href="https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA">▶ Week 6: ECS vs EKS vs Fargate and CloudFormation</a></b> (55 min)<br>Small team, no Kubernetes experience, needs containers. ECS or EKS?</p>

New to subnets and security groups? Watch [▶ Week 2: VPC networking](https://www.youtube.com/watch?v=F8ZDbHkEUS0&list=PLMIo9wW6ySrA) first, because this lab uses both.

The whole series:

<table>
<tr>
<td width="16%" align="center" valign="top"><a href="https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/wkTnMNkhFQc/mqdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 1: IAM and account security"><br>Week 1: IAM</a></td>
<td width="16%" align="center" valign="top"><a href="https://www.youtube.com/watch?v=F8ZDbHkEUS0&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/F8ZDbHkEUS0/mqdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 2: VPC networking: subnets, NAT and security groups"><br>Week 2: VPC</a></td>
<td width="16%" align="center" valign="top"><a href="https://www.youtube.com/watch?v=BxQ3jcuj8RU&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/BxQ3jcuj8RU/mqdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 3: Transit Gateway, Direct Connect and EC2"><br>Week 3: Hybrid and EC2</a></td>
<td width="16%" align="center" valign="top"><a href="https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/1BiA0fMYKN0/mqdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 4: S3 vs EBS vs EFS storage"><br>Week 4: Storage</a></td>
<td width="16%" align="center" valign="top"><a href="https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/PjY-Js7ByrI/mqdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 5: Databases: RDS, Aurora, DynamoDB and Multi-AZ"><br>Week 5: Databases</a></td>
<td width="16%" align="center" valign="top"><a href="https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/vgCEvdXQ4ZQ/mqdefault.jpg" width="100%" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 6: ECS vs EKS vs Fargate and CloudFormation"><br>Week 6: Containers</a></td>
</tr>
</table>

[▶ Play the whole series on YouTube](https://www.youtube.com/playlist?list=PLMIo9wW6ySrA)

---

## Architecture

![WordPress on ECS Fargate behind an Application Load Balancer](diagrams/architecture.svg)

Editable source: [diagrams/architecture.excalidraw](diagrams/architecture.excalidraw) (open it at [excalidraw.com](https://excalidraw.com)).

| Piece | What it does here |
|-------|-------------------|
| **Application Load Balancer** | The only thing the internet can reach. Forwards HTTP to the task and health-checks it. |
| **ECS service** | Keeps one copy of the task running and registers its IP address with the load balancer. |
| **Fargate task** | Two containers sharing one network interface: WordPress on port 80, MySQL on `localhost:3306`. |
| **Security groups** | Load balancer: port 80 from anywhere. Task: port 80 from the load balancer's group only. |
| **Secrets Manager** | Generates a 32-character database password. Nobody types it or sees it. |
| **Task execution role** | Lets ECS pull the images, write logs and read that one secret. Nothing else. |
| **CloudWatch Logs** | Output of both containers, kept for 7 days. |

**This is a lab, not production.** The database runs inside the task, so your posts disappear when the task stops, and the site is served over plain HTTP. [Take it further](#take-it-further) lists what a real deployment adds.

---

## Do the Lab (20 minutes)

You need the AWS CLI (v2) signed in to an account where you may create ECS, load balancer, IAM and Secrets Manager resources, and a Region that still has its default VPC.

### 1. Deploy

```bash
scripts/deploy.sh
```

The script finds the default VPC and two of its subnets, then runs one command:

```bash
aws cloudformation deploy --stack-name lab3-wordpress-ecs \
  --template-file cloudformation/template.yaml \
  --capabilities CAPABILITY_IAM \
  --parameter-overrides VpcId=<vpc-id> SubnetIds=<subnet-1>,<subnet-2>
```

It takes about five minutes. Most of that is the service waiting for MySQL to become healthy, WordPress to start, and the load balancer to pass two health checks. The last line printed is the address.

### 2. Check it

Open the address. WordPress asks for a language, which means it reached its database:

![The WordPress install page served through the load balancer](screenshots/01-wordpress-install-page.png)

In the console, **ECS → Clusters → your cluster → the service** shows one running task and a successful deployment:

![The ECS service with one running task](screenshots/02-ecs-service-running.jpg)

Now check the parts you cannot see in a browser:

```bash
STACK=lab3-wordpress-ecs
out() { aws cloudformation describe-stacks --stack-name $STACK --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue" --output text; }

# The service wants 1 task and has 1
aws ecs describe-services --cluster $(out ClusterName) --services $(out ServiceName) \
  --query 'services[0].[status,runningCount,desiredCount]' --output text          # ACTIVE 1 1

# Both containers are up; MySQL reports healthy
TASK=$(aws ecs list-tasks --cluster $(out ClusterName) --query 'taskArns[0]' --output text)
aws ecs describe-tasks --cluster $(out ClusterName) --tasks $TASK \
  --query 'tasks[0].containers[].[name,lastStatus,healthStatus]' --output text

# A fresh WordPress redirects to its installer
curl -s -o /dev/null -w "%{http_code} %{redirect_url}\n" $(out WordPressUrl)/      # 302 .../wp-admin/install.php
```

The task has a public IP address (it needs one to pull its images, because public subnets have no NAT gateway). Try to reach it directly and the connection times out: its security group accepts port 80 from the load balancer only.

### 3. Try it yourself

1. **Kill the task.** `aws ecs stop-task --cluster <cluster> --task <task-arn>`, then watch the service start a replacement. Reload the site: WordPress asks you to install again. Why? (The database lived in the stopped task.)
2. **Read the logs.** `aws logs tail $(out LogGroupName) --since 10m`. Which stream prefix belongs to which container?
3. **Find the password.** Open the task definition in the console. You see the secret's ARN, not its value. Now look at the execution role: which single statement lets ECS read it?
4. **Change the target type** in the template from `ip` to `instance` and deploy. Read the error. (Fargate tasks have no EC2 instance to register.)

### 4. Clean up

```bash
scripts/destroy.sh
```

Everything is in the one stack, so deleting it removes the load balancer, the service, the secret and the roles.

---

## Take It Further

[Lab 6](../Lab-06-WordPress-EC2-ECS-EKS/README.md) closes the first four gaps below and runs the same site on EC2 and EKS too.

What a production WordPress on ECS adds, roughly in the order you would add it:

| Gap in this lab | What fixes it |
|-----------------|---------------|
| Database dies with the task | Amazon RDS for MySQL or Aurora, in private subnets |
| Uploads and plugins die with the task | Amazon EFS mounted at `wp-content` |
| Plain HTTP | An ACM certificate on the load balancer, or CloudFront in front of it |
| One task, one Availability Zone at a time | `DesiredCount: 2` or more, plus service auto scaling (needs the shared database and EFS first) |
| Task has a public IP | Private subnets with a NAT gateway or VPC endpoints |
| No web firewall | AWS WAF on the load balancer or on CloudFront |

The [original CLI walkthrough](docs/MANUAL_CLI_WALKTHROUGH.md) builds several of these by hand; it is older and was not re-tested in this refresh. Background reading: [ECS learning guide](docs/AWS_ECS_LEARNING_GUIDE.md) and [security notes](docs/SECURITY.md).

## Troubleshooting

| Symptom | Likely cause |
|---------|--------------|
| Stack sits in `CREATE_IN_PROGRESS` on the service for more than 10 minutes | The task keeps failing. Read the stopped task's reason in the ECS console and the log group. |
| `CannotPullContainerError` | The subnets are not public, or `AssignPublicIp` was turned off, so the task cannot reach the image registry. |
| 503 from the load balancer | No healthy target yet. Wait a minute after the stack completes, then check target health. |
| "This region has no default VPC" | Run `aws ec2 create-default-vpc`, or pass your own `VpcId` and two public `SubnetIds`. |

---

## License

MIT License - Free to use for learning and commercial projects.

---

Created by **[Shashank Chinchli](https://www.linkedin.com/in/shashankk/)** ([GitHub: schinchli](https://github.com/schinchli)), an AWS Solutions Architect and Golden Jacket Holder, as part of the *Architecting on AWS Hands-on Labs Series*.
