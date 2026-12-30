# AWS IAM Hands-On Lab: Users, Policies and Least Privilege (IAM 101)

[![AWS](https://img.shields.io/badge/AWS-IAM-FF9900?logo=amazon-aws)](https://aws.amazon.com/iam/)
[![Service](https://img.shields.io/badge/Service-Identity%20%26%20Access-blue)](https://docs.aws.amazon.com/IAM/latest/UserGuide/)
![Difficulty](https://img.shields.io/badge/Difficulty-Beginner-brightgreen)
![Duration](https://img.shields.io/badge/Duration-10%20mins-lightgrey)

> **Architecting on AWS** - Hands-on Lab Series
> **Level:** Beginner | **Time:** 10 minutes | **Cost:** Free (IAM has no charges)

**What you will learn**

- How IAM users, groups, roles and policies fit together
- How IAM decides a request: implicit deny, allow, and explicit deny
- Why `AdministratorAccess` already includes billing, and how one Deny statement removes it
- How to prove what a user may do with the IAM policy simulator, without creating access keys

**In a hurry?** Jump to [Do the Lab](#do-the-lab-10-minutes): one command to deploy with CloudFormation or Terraform, one to check, one to clean up.

**Learning path: Part 1, step 1 of 5** ([see the whole path](../../README.md#learning-path-watch-then-build))

| Before this lab | Watch first | After this lab |
|---|---|---|
| start here | [Week 1: IAM and account security](https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA) | [Lab 2: S3 and CloudFront](../Lab-02-S3-CloudFront-Static-Website/README.md) |


---

AWS Identity and Access Management (IAM) is the backbone of cloud security—and mastering it is non-negotiable for anyone working with AWS. In this beginner-friendly, hands-on IAM 101 lab, you’ll learn how to securely manage users, roles, and permissions, apply the principle of least privilege, and avoid common misconfigurations that lead to real-world cloud breaches. Designed for aspiring cloud engineers, DevOps professionals, and security practitioners, this 20-minute, free AWS IAM tutorial helps you build a strong security foundation that applies to every AWS service and workload.

---

## Watch the Video Series (SAA-C03 Exam Prep)

<p align="center"><a href="https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/wkTnMNkhFQc/maxresdefault.jpg" width="320" height="180" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 1: IAM and account security"></a><br><b>Watch before this lab: <a href="https://www.youtube.com/watch?v=wkTnMNkhFQc&list=PLMIo9wW6ySrA">▶ Week 1: IAM and account security</a></b> (74 min)<br>One explicit Deny can sink a request that ten policies allow. Do you know why?</p>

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

## Table of Contents

1. [What is AWS IAM?](#what-is-aws-iam)
2. [IAM Users and Permissions](#iam-users-and-permissions)
3. [When to Use Root User](#when-to-use-root-user)
4. [Principle of Least Privilege](#principle-of-least-privilege)
5. [What You Build in This Lab](#what-you-build-in-this-lab)
6. [Do the Lab](#do-the-lab-10-minutes)
7. [Cleanup](#cleanup)
8. [AWS Documentation Links](#aws-documentation-links)

---

## What is AWS IAM?

**AWS Identity and Access Management (IAM)** is a web service that helps you securely control access to AWS resources. With IAM, you can centrally manage:

- **Authentication** - Who can sign in (identity)
- **Authorization** - What they can do (permissions)

### IAM Components

| Component | Description | Example |
|-----------|-------------|---------|
| **Users** | Individual identities with long-term credentials | `developer-john`, `admin-sarah` |
| **Groups** | Collection of users with shared permissions | `developers`, `admins` |
| **Roles** | Temporary identities assumable by users/services | `EC2-S3-Access-Role` |
| **Policies** | JSON documents defining permissions | `AmazonS3FullAccess` |

---

## IAM Users and Permissions

### What is an IAM User?

An **IAM user** is an identity within your AWS account that represents a person or application. Each user has:

- A unique name within the account
- Security credentials (password and/or access keys)
- Permissions defined by attached policies

### Types of Credentials

| Credential Type | Use Case | Best Practice |
|-----------------|----------|---------------|
| **Console Password** | AWS Management Console login | Enable MFA, enforce strong passwords |
| **Access Keys** | CLI/SDK/API access | Rotate regularly, never commit to code |
| **SSH Keys** | CodeCommit access | Use for git operations |

### Permission Types

```
┌─────────────────────────────────────────────────────────────────┐
│                    IAM PERMISSION TYPES                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌─────────────────────┐    ┌─────────────────────┐            │
│  │  Identity-Based     │    │  Resource-Based     │            │
│  │  Policies           │    │  Policies           │            │
│  │                     │    │                     │            │
│  │  Attached to:       │    │  Attached to:       │            │
│  │  • Users            │    │  • S3 Buckets       │            │
│  │  • Groups           │    │  • SQS Queues       │            │
│  │  • Roles            │    │  • KMS Keys         │            │
│  └─────────────────────┘    └─────────────────────┘            │
│                                                                 │
│  ┌─────────────────────┐    ┌─────────────────────┐            │
│  │  AWS Managed        │    │  Customer Managed   │            │
│  │  Policies           │    │  Policies           │            │
│  │                     │    │                     │            │
│  │  • Pre-built by AWS │    │  • Created by you   │            │
│  │  • Common use cases │    │  • Specific to your │            │
│  │  • Cannot modify    │    │    requirements     │            │
│  └─────────────────────┘    └─────────────────────┘            │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

### IAM Users vs IAM Roles

| Aspect | IAM Users | IAM Roles |
|--------|-----------|-----------|
| **Credentials** | Long-term (password, access keys) | Temporary (auto-rotated) |
| **Use Case** | Human users needing persistent access | Applications, services, cross-account |
| **Best For** | Individual developers, admins | EC2, Lambda, federated users |
| **Security** | Requires manual key rotation | Automatic credential rotation |

**AWS Recommendation:** Use IAM roles for workloads and federated access. Use IAM users only when long-term credentials are absolutely required.

---

## When to Use Root User

### What is the Root User?

The **root user** is the identity that has complete access to all AWS services and resources in the account. It's created when you first create an AWS account using an email address and password.

### Root User Best Practices

| Practice | Why |
|----------|-----|
| **Enable MFA** | Protects against credential theft |
| **Don't create access keys** | Reduces risk of key exposure |
| **Use only when required** | Limits exposure of root credentials |
| **Store credentials securely** | Prevent unauthorized access |
| **Monitor root activity** | CloudTrail logs all root actions |

### Tasks That REQUIRE Root User

Based on [AWS Documentation](https://docs.aws.amazon.com/IAM/latest/UserGuide/root-user-tasks.html), only root can:

#### Account Management
- Change account settings (email, root password)
- Close your AWS account
- Restore IAM user permissions (if admin locked out)

#### Billing
- Activate IAM access to Billing console
- View certain tax invoices (VAT)

#### AWS GovCloud
- Sign up for AWS GovCloud (US)
- Request GovCloud root user access keys

#### Amazon S3
- Configure MFA Delete on S3 bucket
- Edit/delete S3 bucket policy that denies all principals

#### Amazon SQS
- Edit/delete SQS policy that denies all principals

#### Other Services
- Register as seller in Reserved Instance Marketplace
- Recover unmanageable AWS KMS key
- Link AWS account to Mechanical Turk

### When NOT to Use Root

**Never use root for:**
- Day-to-day administrative tasks
- Creating or managing resources
- Running applications
- Any task an IAM user/role can do

```
┌─────────────────────────────────────────────────────────────────┐
│                     ROOT USER DECISION TREE                     │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  Is this task on the "Root Required" list?                      │
│           │                                                     │
│     ┌─────┴─────┐                                               │
│     │           │                                               │
│    YES          NO                                              │
│     │           │                                               │
│     ▼           ▼                                               │
│  Use Root    Use IAM User/Role                                  │
│  (with MFA)  (with least privilege)                             │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## Principle of Least Privilege

### Definition

The **Principle of Least Privilege** means granting only the minimum permissions necessary for users, roles, and services to perform their required tasks—nothing more.

### Why It Matters

| Risk Without Least Privilege | Impact |
|------------------------------|--------|
| Compromised credentials | Attacker gains excessive access |
| Accidental deletions | User deletes critical resources |
| Compliance violations | Fails SOC2, HIPAA, PCI audits |
| Audit complexity | Hard to track who did what |

### Implementation Strategy

#### 1. Start with Zero Permissions
```json
{
  "Version": "2012-10-17",
  "Statement": []
}
```
Add permissions incrementally as needed.

#### 2. Use AWS Managed Policies as Starting Point
- `AmazonS3ReadOnlyAccess` instead of `AmazonS3FullAccess`
- `AmazonEC2ReadOnlyAccess` for monitoring-only users

#### 3. Create Custom Policies for Specific Needs
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:ListBucket"
      ],
      "Resource": [
        "arn:aws:s3:::my-specific-bucket",
        "arn:aws:s3:::my-specific-bucket/*"
      ]
    }
  ]
}
```

#### 4. Use IAM Access Analyzer
- Generates least-privilege policies from CloudTrail logs
- Identifies unused permissions
- Validates policies against best practices

#### 5. Add Conditions for Extra Security
```json
{
  "Condition": {
    "IpAddress": {"aws:SourceIp": "203.0.113.0/24"},
    "Bool": {"aws:SecureTransport": "true"}
  }
}
```

#### 6. Use aws:CalledVia for Service-Based Access Control

The `aws:CalledVia` condition key restricts access based on **which AWS service made the request**. This is powerful for enforcing Infrastructure as Code:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AllowS3OnlyViaCloudFormation",
      "Effect": "Allow",
      "Action": "s3:*",
      "Resource": "*",
      "Condition": {
        "ForAnyValue:StringEquals": {
          "aws:CalledVia": ["cloudformation.amazonaws.com"]
        }
      }
    },
    {
      "Sid": "DenyDirectS3Access",
      "Effect": "Deny",
      "Action": "s3:*",
      "Resource": "*",
      "Condition": {
        "Null": {"aws:CalledVia": "true"}
      }
    }
  ]
}
```

**Result:**
- Direct `aws s3 ls` → ❌ Denied
- CloudFormation creating S3 bucket → ✅ Allowed

See [CALLEDVIA_CONDITION_EXAMPLE.md](./docs/CALLEDVIA_CONDITION_EXAMPLE.md) for full demo.

### Least Privilege Hierarchy

```
┌─────────────────────────────────────────────────────────────────┐
│                  PERMISSION LEVELS (Least to Most)              │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  Level 1: Read-Only          ██░░░░░░░░░░░░░░░░░░  10%         │
│           View resources, no changes                            │
│                                                                 │
│  Level 2: Service-Specific   ██████░░░░░░░░░░░░░░  30%         │
│           Full access to ONE service (our user1-3)              │
│                                                                 │
│  Level 3: Power User         ████████████░░░░░░░░  60%         │
│           Most services, no IAM                                 │
│                                                                 │
│  Level 4: Administrator      ██████████████████░░  90%         │
│           All services, billing denied (our user4)              │
│                                                                 │
│  Level 5: Administrator      ████████████████████  95%         │
│           All services + billing (our user5)                    │
│                                                                 │
│  Level 6: Root               ████████████████████  100%        │
│           Everything + account controls                         │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## What You Build in This Lab

![Five IAM users, the policy evaluation order, and what each can reach](diagrams/architecture.svg)

Editable source: [diagrams/architecture.excalidraw](diagrams/architecture.excalidraw) (open it at [excalidraw.com](https://excalidraw.com)).

Five IAM users, each with a different permission level. None of them gets a console password or an access key, so nothing can sign in as them and the lab is free.

| User | Role | Policy | What it may do |
|------|------|--------|----------------|
| **user1** | S3 administrator | `AmazonS3FullAccess` | S3 only |
| **user2** | EC2 administrator | `AmazonEC2FullAccess` | EC2, VPC and EBS only |
| **user3** | DynamoDB administrator | `AmazonDynamoDBFullAccess` | DynamoDB, plus the few Lambda, CloudWatch and SNS actions that policy carries |
| **user4** | Administrator without billing | `AdministratorAccess` + inline `DenyBilling` | Every service; billing, cost and account closure explicitly denied |
| **user5** | Administrator | `AdministratorAccess` | Everything, billing included |

Two things here surprise most people, and both come up in the exam:

1. **`AdministratorAccess` already includes billing.** It allows every action on every resource, and billing actions (`billing:*`, `ce:*`, `payments:*`) are ordinary IAM actions. Attaching the `Billing` job-function policy to an administrator adds nothing.
2. **An explicit Deny always wins.** user4 has the same `AdministratorAccess` as user5. The only difference is a ten-line inline policy with `"Effect": "Deny"`, and that is enough to shut billing off. No Allow anywhere can override it.

### Access matrix (as IAM evaluates it)

| Action | user1 | user2 | user3 | user4 | user5 |
|--------|:-----:|:-----:|:-----:|:-----:|:-----:|
| `s3:ListAllMyBuckets` | ✅ | ❌ | ❌ | ✅ | ✅ |
| `ec2:DescribeInstances` | ❌ | ✅ | ❌ | ✅ | ✅ |
| `dynamodb:ListTables` | ❌ | ❌ | ✅ | ✅ | ✅ |
| `lambda:InvokeFunction` | ❌ | ❌ | ❌ | ✅ | ✅ |
| `iam:ListUsers` | ❌ | ❌ | ❌ | ✅ | ✅ |
| `billing:GetBillingData` | ❌ | ❌ | ❌ | ⛔ explicit deny | ✅ |
| `ce:GetCostAndUsage` | ❌ | ❌ | ❌ | ⛔ explicit deny | ✅ |

❌ is an *implicit* deny: nothing allows the action. ⛔ is an *explicit* deny: a policy forbids it.

---

## Do the Lab (10 minutes)

You need the AWS CLI signed in as a user or role that may create IAM users. Pick **one** of the two deployments; they build the same thing.

### Option A: CloudFormation

```bash
aws cloudformation deploy \
  --stack-name lab1-iam-fundamentals \
  --template-file cloudformation/template.yaml \
  --capabilities CAPABILITY_NAMED_IAM \
  --parameter-overrides UserPrefix=lab1-
```

`CAPABILITY_NAMED_IAM` is your acknowledgement that the template creates IAM users with fixed names. CloudFormation refuses to do that silently.

![The stack's five IAM users in the CloudFormation console](screenshots/03-cloudformation-resources.jpg)

### Option B: Terraform

```bash
cd terraform
terraform init
terraform apply -var user_prefix=lab1-   # 11 resources: 5 users, 5 policy attachments, 1 inline policy
```

Other variables: `region` (default `us-east-1`), `create_access_keys` (default `false`; see [ACCESS_KEY_EXAMPLE.md](./docs/ACCESS_KEY_EXAMPLE.md) before turning it on) and `create_user_group` (default `false`).

### Check it

Open **IAM → Users** and filter by `lab1-`:

![Five lab users in the IAM console](screenshots/01-iam-users.jpg)

Open `lab1-user4`. It has the managed policy and the inline deny side by side:

![user4 with AdministratorAccess and the DenyBilling inline policy](screenshots/02-user4-explicit-deny.jpg)

Now ask IAM what each user may do. The script uses the policy simulator, so it needs no access keys and changes nothing:

```bash
scripts/verify.sh lab1-
```

```text
user          s3:ListAllMyBuckets  ec2:DescribeInstances  dynamodb:ListTables  lambda:InvokeFunction  iam:ListUsers  billing:GetBillingData  ce:GetCostAndUsage
lab1-user1    allowed              implicitDeny           implicitDeny         implicitDeny           implicitDeny   implicitDeny            implicitDeny
lab1-user2    implicitDeny         allowed                implicitDeny         implicitDeny           implicitDeny   implicitDeny            implicitDeny
lab1-user3    implicitDeny         implicitDeny           allowed              implicitDeny           implicitDeny   implicitDeny            implicitDeny
lab1-user4    allowed              allowed                allowed              allowed                allowed        explicitDeny            explicitDeny
lab1-user5    allowed              allowed                allowed              allowed                allowed        allowed                 allowed
```

### Try it yourself

1. Predict the result, then run it: `aws iam simulate-principal-policy --policy-source-arn arn:aws:iam::111122223333:user/lab1-user3 --action-names lambda:ListFunctions` (replace `111122223333` with your account number). Why is it `allowed`? Read `AmazonDynamoDBFullAccess` to find out. "FullAccess" policies are often wider than their name.
2. Attach `AdministratorAccess` a second time to user4 through a group. Does billing open up? (No. Explicit deny still wins.)
3. Replace user1's `AmazonS3FullAccess` with a policy that allows only `s3:GetObject` on one bucket. That is least privilege in practice.

---

## Cleanup

Use the same tool you deployed with.

```bash
# CloudFormation
aws cloudformation delete-stack --stack-name lab1-iam-fundamentals
aws cloudformation wait stack-delete-complete --stack-name lab1-iam-fundamentals

# Terraform
terraform destroy -var user_prefix=lab1-
```

Confirm nothing is left:

```bash
aws iam list-users --query 'Users[?starts_with(UserName,`lab1-`)].UserName'   # expect []
```

---

## AWS Documentation Links

### Official AWS Documentation

| Topic | Link |
|-------|------|
| **IAM User Guide** | [docs.aws.amazon.com/IAM/latest/UserGuide/](https://docs.aws.amazon.com/IAM/latest/UserGuide/) |
| **IAM Best Practices** | [docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html) |
| **Root User Tasks** | [docs.aws.amazon.com/IAM/latest/UserGuide/root-user-tasks.html](https://docs.aws.amazon.com/IAM/latest/UserGuide/root-user-tasks.html) |
| **Root User Best Practices** | [docs.aws.amazon.com/IAM/latest/UserGuide/root-user-best-practices.html](https://docs.aws.amazon.com/IAM/latest/UserGuide/root-user-best-practices.html) |
| **Least Privilege** | [docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html#grant-least-privilege](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html#grant-least-privilege) |
| **IAM Access Analyzer** | [docs.aws.amazon.com/IAM/latest/UserGuide/what-is-access-analyzer.html](https://docs.aws.amazon.com/IAM/latest/UserGuide/what-is-access-analyzer.html) |
| **IAM Policy Reference** | [docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies.html](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies.html) |
| **Condition Keys (aws:CalledVia)** | [docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_condition-keys.html](https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_policies_condition-keys.html) |

### Recommended Blog Posts

| Topic | Link |
|-------|------|
| **Least Privileged Permissions for Service Actions** | [aws.amazon.com/blogs/security/how-to-define-least-privileged-permissions-for-actions-called-by-aws-services/](https://aws.amazon.com/blogs/security/how-to-define-least-privileged-permissions-for-actions-called-by-aws-services/) |

### IAM Tools and Reference Pages

| Resource | Link |
|----------|------|
| **IAM Policy Simulator** | [policysim.aws.amazon.com](https://policysim.aws.amazon.com/) |
| **AWS Managed Policies** | [docs.aws.amazon.com/aws-managed-policy/latest/reference/policy-list.html](https://docs.aws.amazon.com/aws-managed-policy/latest/reference/policy-list.html) |
| **Security Best Practices** | [docs.aws.amazon.com/wellarchitected/latest/security-pillar/](https://docs.aws.amazon.com/wellarchitected/latest/security-pillar/) |
| **IAM Identity Center** | [docs.aws.amazon.com/singlesignon/latest/userguide/](https://docs.aws.amazon.com/singlesignon/latest/userguide/) |

### AWS Training

| Course | Link |
|--------|------|
| **AWS Security Fundamentals** | [aws.amazon.com/training/learn-about/security/](https://aws.amazon.com/training/learn-about/security/) |
| **IAM Foundations** | [explore.skillbuilder.aws](https://explore.skillbuilder.aws/learn/course/internal/view/elearning/120/introduction-to-aws-identity-and-access-management-iam) |

---

## Summary

### Key Takeaways

1. **IAM Users** have long-term credentials; use **IAM Roles** for applications
2. **Root User** should only be used for account-level tasks that require it
3. **Principle of Least Privilege** = minimum permissions needed for the task
4. **Start restrictive**, add permissions as needed
5. **Use IAM Access Analyzer** to identify unused permissions
6. **Enable MFA** on all accounts, especially root
7. **Use aws:CalledVia** to enforce Infrastructure as Code access patterns

### Files in This Lab

| File | Description |
|------|-------------|
| [ACCESS_KEY_EXAMPLE.md](./docs/ACCESS_KEY_EXAMPLE.md) | How to create and use IAM access keys |
| [CALLEDVIA_CONDITION_EXAMPLE.md](./docs/CALLEDVIA_CONDITION_EXAMPLE.md) | Restrict access to service-only calls |
| [terraform/](./terraform/) | Terraform to create the lab users |
| [cloudformation/template.yaml](./cloudformation/template.yaml) | The same lab as one CloudFormation template |
| [scripts/verify.sh](./scripts/verify.sh) | Prints the access matrix from the IAM policy simulator |

### Permission Recommendation by Role

| Role Type | Recommended Approach |
|-----------|---------------------|
| Developers | Service-specific access (like user1-3) |
| DevOps | Power user or scoped admin |
| Administrators | Admin with billing denied (like user4) |
| Finance/Billing | The `Billing` job-function policy alone, not admin |
| Account Management | Root user (rarely, with MFA) |

### Golden Rule

> **Always use the user with the LEAST permissions needed for the task.**

---

---

AWS IAM is the foundation of cloud security. Whether you’re deploying your first workload or architecting multi-account environments, understanding IAM determines how secure—and scalable—your AWS environment will be. This hands-on IAM 101 lab equips you with real-world skills you’ll use across every AWS service, from EC2 and S3 to Lambda and Bedrock.

**Don't just read—build.** Deploy the lab, test permission boundaries, and master AWS IAM the right way.

---

## License

MIT License - Free to use for learning and commercial projects.

---

Created by **[Shashank Chinchli](https://www.linkedin.com/in/shashankk/)** ([GitHub: schinchli](https://github.com/schinchli)), an AWS Solutions Architect and Golden Jacket Holder, as part of the *Architecting on AWS Hands-on Labs Series*.

**Sources**: [AWS IAM Documentation](https://docs.aws.amazon.com/IAM/latest/UserGuide/), [AWS Security Best Practices](https://docs.aws.amazon.com/wellarchitected/latest/security-pillar/)
