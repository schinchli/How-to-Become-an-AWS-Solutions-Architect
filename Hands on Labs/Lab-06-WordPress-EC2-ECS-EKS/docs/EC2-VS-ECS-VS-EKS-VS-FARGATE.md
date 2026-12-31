# EC2 vs ECS vs EKS vs Fargate: How the Concepts Map, With Diagrams

Amazon EC2 gives you a server. Amazon ECS and Amazon EKS are orchestrators: they decide which containers run and keep them running. AWS Fargate is neither. It is serverless compute that ECS or EKS can use, so you do not manage servers.

This guide maps every building block of one platform to its equivalent on the others, using one real application: the WordPress site from [Lab 6](../README.md), deployed on all three.

**On this page:** [Quick answer](#quick-answer-which-one-should-you-use) · [Concept mapping](#concept-mapping-ec2-ecs-and-eks) · [Where Fargate fits](#where-does-aws-fargate-fit) · [Who runs what](#who-runs-what-you-or-aws) · [Failures](#what-happens-when-something-fails) · [IAM](#iam-roles-on-ec2-ecs-and-eks) · [Cost](#cost-of-the-same-site-on-each) · [FAQ](#frequently-asked-questions)

---

## Quick Answer: Which One Should You Use?

![Decision tree for choosing between Amazon EC2, ECS on Fargate, ECS on EC2 and Amazon EKS](../diagrams/ec2-vs-ecs-vs-eks-decision-tree.svg)

| Your situation | Start with | Why |
|---|---|---|
| Web app or API in a container, small team | **ECS on Fargate** | No servers to patch, no cluster version to upgrade, no control plane charge |
| You need Kubernetes itself: its API, Helm charts, operators, or a team that knows it | **EKS Auto Mode** | Real Kubernetes, with AWS running the nodes |
| Software that does not run in a container, or a licence tied to a server | **EC2** | Full control of the operating system |
| Containers that need GPUs, privileged mode or an agent on every server | **ECS on EC2**, or **EKS with EC2 nodes** | Fargate supports none of these |
| Steady load that keeps servers busy all day | **ECS or EKS on EC2** | Well-packed instances usually cost less than Fargate |

"We might need Kubernetes later" is not a reason to choose EKS today.

---

## Concept Mapping: EC2, ECS and EKS

![Amazon EC2, ECS and EKS concepts side by side: what runs, the recipe, where it runs, what keeps it running](../diagrams/ec2-ecs-eks-concept-mapping.svg)

If you know one column, you can read the other two:

| What you need | Amazon EC2 | Amazon ECS | Amazon EKS (Kubernetes) |
|---|---|---|---|
| The thing that runs | Instance | Task | Pod |
| The recipe for it | Launch template and user data | Task definition | Pod template, inside a Deployment |
| Keeps the right number running | Auto Scaling group | Service | Deployment |
| Runs one copy on every server | Part of your machine image | Service, daemon type (not on Fargate) | DaemonSet |
| Runs once and finishes | A script | `RunTask` | Job |
| Runs on a schedule | cron | Scheduled task (EventBridge Scheduler) | CronJob |
| Adds copies under load | Auto Scaling group policy | Service Auto Scaling | Horizontal Pod Autoscaler |
| Groups everything | Nothing needed | Cluster: a name | Cluster: a real control plane |
| The machine underneath | The instance itself | Fargate, or your EC2 instances | A node: Auto Mode, node group or Fargate |
| Entry point for visitors | Public address or load balancer | Load balancer and target group | Ingress, which creates the load balancer |
| Finds other services by name | Internal load balancer or Route 53 | Service Connect | Service and CoreDNS |
| Plain settings | A file on the server | `environment` in the task definition | ConfigMap |
| Passwords | Read from Secrets Manager by your script | `secrets` in the task definition | Secret, or Secrets Manager through a driver |
| Shared files (Amazon EFS) | A mount in `/etc/fstab` | `efsVolumeConfiguration` | PersistentVolume and claim |
| Health check | Status checks, load balancer | Target group or container health check | Liveness and readiness probes |
| Safe rollout | You build it | Rolling deployment with circuit breaker | Rolling update; you run the rollback |
| Shell access, no SSH | Session Manager | ECS Exec | `kubectl exec` |
| AWS access for your code | Instance profile | Task role | EKS Pod Identity |

### The same mapping in this lab's code

| Piece | EC2 | ECS on Fargate | EKS Auto Mode |
|---|---|---|---|
| Terraform | [ec2.tf](../terraform/ec2.tf) | [ecs.tf](../terraform/ecs.tf) | [eks.tf](../terraform/eks.tf) |
| CloudFormation | [ec2.yaml](../cloudformation/ec2.yaml) | [ecs.yaml](../cloudformation/ecs.yaml) | [eks.yaml](../cloudformation/eks.yaml) |
| Runs WordPress | [User data](../terraform/user-data.sh.tftpl) and Docker | Task definition | [Kubernetes manifest](../kubernetes/wordpress.yaml) |
| Copies | 1 container on 1 server | 2 tasks | 2 Pods |

---

## Where Does AWS Fargate Fit?

ECS and EKS answer "which containers should run?". Fargate and EC2 answer "on which machine?". So the real choice is a pair:

| | **On Fargate** | **On EC2** |
|---|---|---|
| **ECS** | You define tasks. AWS runs the machines. This lab uses it. | You also run instances with the ECS agent, or let ECS Managed Instances do it. |
| **EKS** | Each Pod gets its own isolated machine. No DaemonSets. | Auto Mode (AWS runs the nodes; this lab uses it), managed node groups, or self-managed nodes. |

What Fargate does not support: GPUs, privileged containers and daemon tasks or DaemonSets.

---

## Inside Each Platform

### Amazon EC2: the parts of one server

![Inside an Amazon EC2 instance: AMI, instance type, user data, EBS volume, network interface, security group and IAM role](../diagrams/inside-ec2-instance.svg)

You choose every part and you patch the operating system. Docker restarts a crashed container, but nothing replaces the server.

### Amazon ECS: cluster, service, task and container

![The parts of Amazon ECS: control plane, cluster, service, tasks, containers, task definition and image registry](../diagrams/parts-of-ecs.svg)

The **task definition** is the recipe, a **task** is one running copy, and the **service** keeps the count. A cluster is only a name that groups them.

### Amazon EKS: control plane, nodes and Pods

![The parts of Amazon EKS: API server, etcd, scheduler, controller manager, kubelet, containerd, kube-proxy, VPC CNI and CoreDNS](../diagrams/parts-of-eks.svg)

You send the desired state to the API server and controllers keep working until reality matches it. These are the objects that make up the WordPress site in this lab:

![Kubernetes objects for WordPress on EKS: Ingress, Service, Deployment, Pods, ConfigMap, Secret and volume claim](../diagrams/kubernetes-objects.svg)

Not everything is a Deployment. Which Kubernetes controller to use, and its ECS equivalent:

![Kubernetes controllers and their Amazon ECS equivalents: Deployment, StatefulSet, DaemonSet, Job and CronJob](../diagrams/kubernetes-controllers-vs-ecs.svg)

---

## Who Runs What: You or AWS?

![Shared responsibility for Amazon EC2, ECS on Fargate and EKS Auto Mode](../diagrams/ec2-ecs-eks-shared-responsibility.svg)

The further right you go, the less is yours, with one exception: the **cluster version**. ECS has no version to upgrade. On EKS you choose when to upgrade, but you cannot stay on one version forever.

---

## What Happens When Something Fails?

**One container crashes.** EC2 has no second copy, so visitors see errors until Docker restarts it. ECS and EKS keep answering from the other copy.

![One container crashes: EC2 is down, ECS and EKS stay up on one copy](../diagrams/failure-container-crash.svg)

**The machine is lost.** Now it matters where the copies run. The two ECS tasks are in two Availability Zones, so one survives. If both Pods share one node, EKS goes down too, until Auto Mode adds a node.

![The machine is lost: the ECS task in the second zone survives, EC2 and a single-node EKS go down](../diagrams/failure-machine-lost.svg)

The lesson for EKS: two Pods are not high availability until they run on different nodes. Topology spread constraints do that.

---

## IAM Roles on EC2, ECS and EKS

![IAM roles used by EC2, ECS and EKS: instance role, task execution role, cluster role and node role](../diagrams/iam-roles-ec2-ecs-eks.svg)

| Role | Used by | In this lab |
|---|---|---|
| Instance role (EC2) | Everything on the server | Reads two secrets, allows Session Manager |
| **Task execution role** (ECS) | ECS, before your container starts | Pulls the image, writes logs, reads one secret |
| **Task role** (ECS) | Your code | None: WordPress never calls AWS |
| Cluster role (EKS) | The control plane | Manages nodes, disks and load balancers |
| Node role (EKS) | Each node | Joins the cluster, pulls images |

The two ECS roles are a favourite exam question. *Execution* is for ECS itself, *task* is for your application.

---

## Cost of the Same Site on Each

On-demand list prices in the Mumbai Region (`ap-south-1`), December 2026, running all month. Storage, traffic and tax are extra.

| Platform | What you pay for | About, per month |
|---|---|---|
| EC2 | One `t3.small`, one public address | $20 |
| ECS on Fargate | Two tasks (0.5 vCPU, 1 GB each) and a load balancer | $70 |
| EKS Auto Mode | Control plane ($73 of it), one node and a load balancer | $140 |

EC2 is cheapest here partly because it is one copy with no load balancer. It is not the same level of availability.

---

## Frequently Asked Questions

### What is the difference between ECS and EKS?

Both run containers on AWS. ECS is Amazon's own orchestrator, with fewer parts and no control plane charge. EKS is managed Kubernetes, with the Kubernetes API and its ecosystem, a cluster charge and versions to upgrade.

### Is Fargate an alternative to ECS?

No. Fargate is where containers run. ECS (or EKS) decides which containers run. "ECS vs Fargate" usually means "ECS on EC2 vs ECS on Fargate".

### What is the ECS equivalent of a Kubernetes Pod?

A task. Both hold one or more containers that share a network address. The equivalent of a Deployment is an ECS service, and the equivalent of a Pod template is a task definition.

### Is ECS or EKS better for beginners?

ECS on Fargate. You learn containers, load balancers and IAM roles without also learning Kubernetes.

### Do I need Kubernetes for a single web application?

Rarely. The control plane alone costs about $73 a month, and an application of that size does not use what Kubernetes adds.

### Does the AWS Solutions Architect Associate exam cover ECS, EKS and Fargate?

Yes. Expect "least operational overhead" (Fargate), "existing Kubernetes workloads" (EKS) and "full control of the operating system" (EC2). [Week 6 of the SAA-C03 series](https://www.youtube.com/watch?v=vgCEvdXQ4ZQ&list=PLMIo9wW6ySrA) works through this choice.

---

**Try it:** [Lab 6 deploys the same WordPress on all three](../README.md), with Terraform or CloudFormation. New to containers? Start with [Lab 3: WordPress on ECS Fargate](../../Lab-03-WordPress-ECS/README.md).

Every diagram here has an editable `.excalidraw` source in [diagrams](../diagrams/architecture.excalidraw). Open it at [excalidraw.com](https://excalidraw.com).

---

Created by **[Shashank Chinchli](https://www.linkedin.com/in/shashankk/)** ([GitHub: schinchli](https://github.com/schinchli)), an AWS Solutions Architect and Golden Jacket Holder, as part of the *Architecting on AWS Hands-on Labs Series*. Independent learning notes, not affiliated with Amazon Web Services.
