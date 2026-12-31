# WordPress on AWS Three Ways: EC2 vs ECS Fargate vs EKS Hands-On Lab with Terraform

[![AWS](https://img.shields.io/badge/AWS-Compute%20and%20Containers-FF9900?logo=amazon-aws)](https://aws.amazon.com/containers/)
[![EC2](https://img.shields.io/badge/Service-EC2-orange)](https://aws.amazon.com/ec2/)
[![ECS](https://img.shields.io/badge/Service-ECS%20Fargate-blue)](https://aws.amazon.com/fargate/)
[![EKS](https://img.shields.io/badge/Service-EKS%20Auto%20Mode-326CE5)](https://aws.amazon.com/eks/)
[![Terraform](https://img.shields.io/badge/IaC-Terraform%20%7C%20CloudFormation-7B42BC?logo=terraform)](terraform/README.md)
![Difficulty](https://img.shields.io/badge/Difficulty-Advanced-red)
![Duration](https://img.shields.io/badge/Duration-60%20mins-lightgrey)

> **Architecting on AWS** - Hands-on Lab Series
> **Level:** Advanced | **Time:** 60 minutes, about half of it waiting | **Cost:** about 35 US cents an hour while it runs. Delete it when you finish.

EC2, ECS or EKS? Stop reading comparisons and run the same application on all three. In this hands-on lab you deploy one WordPress site on an Amazon EC2 instance, on Amazon ECS with AWS Fargate, and on Amazon EKS Auto Mode. All three share one Amazon RDS database and one Amazon EFS file system, so the only thing that changes is the platform. Build it with Terraform or CloudFormation.

**What you will learn**

- What each platform takes off your hands, and what stays yours
- How EC2, ECS and EKS concepts map to each other: instance, task and Pod; service and Deployment
- How to move state out of containers, into RDS and EFS, so any copy can stop
- Why two copies of WordPress need shared login salts
- How to pass a database password to a server, a task and a Pod without writing it down
- Where Terraform stops and Kubernetes begins

**Learning path: Part 1, step 6 of 6** ([see the whole path](../../README.md#learning-path-watch-then-build))

| Before this lab | Watch first | Read beside it |
|---|---|---|
| [Lab 3: WordPress on ECS Fargate](../Lab-03-WordPress-ECS/README.md) | [Week 6: ECS vs EKS vs Fargate and CloudFormation](https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA) | [EC2 vs ECS vs EKS vs Fargate: concept map](docs/EC2-VS-ECS-VS-EKS-VS-FARGATE.md) |

---

## Watch the Video Series (SAA-C03 Exam Prep)

<p align="center"><a href="https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/vgCEvdXQ4ZQ/maxresdefault.jpg" width="320" height="180" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 6: ECS vs EKS vs Fargate and CloudFormation"></a><br><b>Watch before this lab: <a href="https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA">▶ Week 6: ECS vs EKS vs Fargate and CloudFormation</a></b> (55 min)<br>Small team, no Kubernetes experience, needs containers. ECS or EKS?</p>

The database and files here come from [▶ Week 5: databases](https://www.youtube.com/watch?v=PjY-Js7ByrI&list=PLMIo9wW6ySrA) and [▶ Week 4: storage](https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA).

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

![One WordPress site on Amazon EC2, Amazon ECS on Fargate and Amazon EKS Auto Mode, sharing RDS, EFS and Secrets Manager](diagrams/architecture.svg)

Editable source: [diagrams/architecture.excalidraw](diagrams/architecture.excalidraw) (open it at [excalidraw.com](https://excalidraw.com)).

| Piece | What it does here |
|-------|-------------------|
| **CloudFront** | Gives each platform an HTTPS address. Caching is off, so you always see which copy answered. |
| **EC2** | One `t3.small` running one container with Docker. No SSH: use Session Manager. |
| **ECS on Fargate** | Two tasks in two Availability Zones behind a load balancer. |
| **EKS Auto Mode** | Two Pods. AWS runs the nodes, and the Ingress creates the load balancer. |
| **RDS for MySQL** | Posts, users and settings, shared by all three. In subnets with no internet route. |
| **EFS** | `wp-content`: uploads, themes and plugins, shared by all three. |
| **Secrets Manager** | Generates the database and admin passwords. Nobody types them. |

### How the platforms compare

| | EC2 | ECS on Fargate | EKS Auto Mode |
|---|---|---|---|
| What runs | Container on an instance | Task | Pod |
| Copies here | 1 | 2 | 2 |
| Who patches the operating system | You | AWS | AWS |
| If a container dies | Docker restarts it; the site is down meanwhile | A new task starts; the other copy answers | It restarts in place; the other copy answers |
| Cost a month for this site | About $20 | About $70 | About $140 |

The full version, with 15 diagrams: **[EC2 vs ECS vs EKS vs Fargate: how the concepts map](docs/EC2-VS-ECS-VS-EKS-VS-FARGATE.md)**.

<details>
<summary><b>One diagram for each platform</b></summary>

![WordPress on Amazon EC2: one server, one container, Session Manager instead of SSH](diagrams/wordpress-on-ec2.svg)

![WordPress on Amazon ECS with AWS Fargate: load balancer, two tasks in two zones, service and task definition](diagrams/wordpress-on-ecs-fargate.svg)

![WordPress on Amazon EKS Auto Mode: Ingress, two Pods, EFS driver and the managed control plane](diagrams/wordpress-on-eks-auto-mode.svg)

</details>

**This is a lab, not production.** Compute runs in public subnets behind security groups to avoid a NAT gateway, the database is in one Availability Zone, and CloudFront reaches the platforms over plain HTTP. [Take it further](#take-it-further) lists what a real deployment adds.

---

## Do the Lab (60 minutes)

You need the AWS CLI (v2) signed in to an account where you may create IAM roles, `kubectl`, `python3`, and Terraform 1.11 or newer for option B. Check with `aws sts get-caller-identity`. The scripts use the Mumbai Region; set `AWS_REGION` to change it.

### 1. Deploy

Pick **one** of the two; they build the same thing. Allow 20 to 30 minutes. The database and the EKS cluster take most of it.

```bash
# Option A: CloudFormation
scripts/deploy.sh cloudformation

# Option B: Terraform
scripts/deploy.sh terraform
```

Either way the script works in the same order:

1. **Shared data and the three platforms.** EC2 comes before ECS and EKS because its first boot installs WordPress into the database.
2. **The Kubernetes objects**, with `kubectl` and [kubernetes/wordpress.yaml](kubernetes/wordpress.yaml).
3. **CloudFront.** Only now does the load balancer that Kubernetes created have a name.
4. **A home page and an article**, written once to the shared database, then a check of all three sites.

Terraform details: [terraform/README.md](terraform/README.md).

### 2. Check it

The script ends with three addresses, one for each platform. You can ask again at any time:

```bash
scripts/check.sh terraform        # or: scripts/check.sh cloudformation
```

```
OK    Amazon EC2                   https://<id>.cloudfront.net
OK    Amazon ECS on AWS Fargate    https://<id>.cloudfront.net
OK    Amazon EKS                   https://<id>.cloudfront.net
```

Open all three. The article is the same. The black bar names the platform and the container that answered:

| EC2 | ECS on Fargate | EKS |
|---|---|---|
| ![WordPress served by Amazon EC2](screenshots/01-wordpress-on-ec2.jpg) | ![WordPress served by Amazon ECS on AWS Fargate](screenshots/02-wordpress-on-ecs-fargate.jpg) | ![WordPress served by Amazon EKS](screenshots/03-wordpress-on-eks.jpg) |

Reload the ECS or EKS page a few times: the container name changes as the load balancer picks another copy.

In the console, the ECS service runs two tasks:

![Amazon ECS service with two running Fargate tasks](screenshots/04-ecs-service-tasks.png)

And the EKS Deployment runs two Pods:

![Amazon EKS Deployment with two running Pods](screenshots/05-eks-deployment-pods.png)

### 3. Try it yourself

```bash
source scripts/lib.sh terraform   # or: cloudformation. Run this in a new terminal: it changes shell settings.
kubeconfig
```

1. **Delete a Pod** and keep reloading the EKS site: `kubectl -n wordpress delete pod <name>`. Who starts the new one?
2. **Stop an ECS task** in the console and do the same. What is different about the new task? (It has a new ID and a new IP address. The service never repairs a task, it replaces it.)
3. **Stop the EC2 instance.** What brings the site back? (Only you.)
4. **Sign in** as `wpadmin` on one platform and publish a post. Open the others. Why is it already there? The password is in Secrets Manager, in the secret with `admin` in its name.
5. Find the eight `put your unique phrase here` values in the code. The WordPress image normally generates random login salts for each container. What would happen to your login with two copies? (One copy would reject the cookie from the other. With this placeholder, WordPress stores one set in the shared database.)

### 4. Clean up

```bash
scripts/destroy.sh terraform      # or: scripts/destroy.sh cloudformation
```

This deletes the posts, the files and the database snapshot as well. The script removes the Kubernetes namespace first. If you delete the cluster while the Ingress still exists, its load balancer stays behind, costs money and blocks the deletion of the network.

---

## Take It Further

| Gap in this lab | What fixes it |
|-----------------|---------------|
| CloudFront reaches the platforms over plain HTTP, and anyone can bypass it | A certificate on each load balancer, and CloudFront VPC origins |
| Compute has public addresses | Private subnets with a NAT gateway or VPC endpoints |
| One database, one Availability Zone | RDS Multi-AZ |
| One EC2 instance | A launch template, an Auto Scaling group and a load balancer |
| Both Pods can land on one node | Topology spread constraints |
| A fixed number of copies | ECS Service Auto Scaling, and the Horizontal Pod Autoscaler |
| Every page is built again for every visitor | CloudFront caching for static files and signed-out visitors |
| Terraform state on your laptop | An S3 backend with state locking |

## Troubleshooting

| Symptom | Likely cause |
|---------|--------------|
| Terraform waits a long time on `terraform_data.wordpress_ready` | The EC2 first boot failed. Connect with Session Manager and read `/var/log/cloud-init-output.log`. |
| ECS tasks stop with `ResourceInitializationError` | The task cannot reach EFS or Secrets Manager. Check the port 2049 rule and the execution role. |
| Pods stay `Pending` | Auto Mode is still adding a node. Wait two minutes, then `kubectl -n wordpress describe pod <name>`. |
| `kubectl` says you must be logged in | The cluster trusts only the identity that created it. Use the same AWS profile, or add an EKS access entry. |
| The network will not delete | A load balancer made by Kubernetes is still there. Delete it in the EC2 console, with its security groups, and run `scripts/destroy.sh` again. |
| 502 or 504 from CloudFront | The platform behind it is not ready, or its address changed. Run `scripts/deploy.sh` again. |

---

## License

MIT License - Free to use for learning and commercial projects.

---

Created by **[Shashank Chinchli](https://www.linkedin.com/in/shashankk/)** ([GitHub: schinchli](https://github.com/schinchli)), an AWS Solutions Architect and Golden Jacket Holder, as part of the *Architecting on AWS Hands-on Labs Series*.
