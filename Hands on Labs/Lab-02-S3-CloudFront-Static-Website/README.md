# Host a Static Website on AWS S3 and CloudFront: Hands-On Lab with CloudFormation and Terraform

[![AWS](https://img.shields.io/badge/AWS-Storage%20%26%20CDN-FF9900?logo=amazon-aws)](https://aws.amazon.com/s3/)
[![S3](https://img.shields.io/badge/Service-S3-green)](https://aws.amazon.com/s3/)
[![CloudFront](https://img.shields.io/badge/Service-CloudFront-blue)](https://aws.amazon.com/cloudfront/)
[![Difficulty](https://img.shields.io/badge/Difficulty-Beginner-brightgreen)]()
[![Duration](https://img.shields.io/badge/Duration-15%20mins-lightgrey)]()

> **Architecting on AWS** - Hands-on Lab Series
> **Level:** Beginner | **Time:** 15 minutes | **Cost:** ~$0.02-0.05/month

**Learning path: step 2 of 4** ([see the whole path](../../README.md#learning-path-watch-then-build))

| Before this lab | Watch first | After this lab |
|---|---|---|
| [Lab 1: IAM](../Lab-01-IAM-Fundamentals/README.md) | [Week 4: S3, EBS and EFS storage](https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA) | [Lab 3: WordPress on ECS Fargate](../Lab-03-WordPress-ECS/README.md) |


---

Deploy a serverless, secure, and globally distributed static website on AWS. This lab teaches you how to leverage S3 for storage and CloudFront CDN for global delivery with Origin Access Control (OAC) for security.

---

## Watch the Video Series (SAA-C03 Exam Prep)

<p align="center"><a href="https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA"><img src="https://img.youtube.com/vi/1BiA0fMYKN0/maxresdefault.jpg" width="320" height="180" alt="Watch on YouTube: AWS Solutions Architect Associate SAA-C03 exam prep, Week 4: S3 vs EBS vs EFS storage"></a><br><b>Watch before this lab: <a href="https://www.youtube.com/watch?v=1BiA0fMYKN0&list=PLMIo9wW6ySrA">▶ Week 4: S3 vs EBS vs EFS storage</a></b> (58 min)<br>User uploads, an OS disk, shared files: three needs, three services. Match them.</p>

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

## What We're Building

A production-ready static website hosted on **Amazon S3** with **CloudFront CDN** for global delivery and **Origin Access Control (OAC)** for security.

### Key Features
- **Serverless** - No servers to manage or patch
- **Secure** - HTTPS only, private S3 bucket
- **Fast** - Global CDN with 400+ edge locations
- **Cost-effective** - ~$0.02-0.05/month for low traffic sites

### Use Cases
- Portfolio websites
- Documentation sites
- Landing pages
- Single-page applications (SPAs)
- Game hosting (like our 2048 demo)

---

**In a hurry?** Jump to [Do the Lab](#do-the-lab-15-minutes): one command to deploy with CloudFormation or Terraform, four `curl` checks, one command to clean up.

---

## Architecture

![A private S3 bucket served by CloudFront through origin access control](diagrams/architecture.svg)

Editable source: [diagrams/architecture.excalidraw](diagrams/architecture.excalidraw) (open it at [excalidraw.com](https://excalidraw.com)). The same flow as a Mermaid diagram:

```mermaid
flowchart TB
    subgraph Internet
        U["Users Worldwide"]
    end

    subgraph AWS["AWS Cloud"]
        subgraph Edge["CloudFront Edge (400+ Locations)"]
            CF["CloudFront Distribution<br/>HTTPS + HTTP/2 + Compression"]
        end

        subgraph Origin["Origin Region (us-east-1)"]
            OAI["Origin Access Control"]
            S3["S3 Bucket<br/>(Private)"]
        end

        ACM["CloudFront default<br/>TLS certificate"]
    end

    U -->|"1. HTTPS Request"| CF
    CF -->|"2. Cache Miss"| OAI
    OAI -->|"3. Signed request"| S3
    S3 -->|"4. Content"| CF
    CF -->|"5. Response"| U
    ACM -.->|"TLS"| CF

    style CF fill:#FF9900,color:#232F3E
    style S3 fill:#3F8624,color:white
    style OAI fill:#146EB4,color:white
```

### Request Flow

```
User → CloudFront Edge → [Cache Hit?] → Return Cached Content
                              ↓ No
                         OAC-signed request → S3 Bucket → Cache & Return
```

### Components

| Component | Purpose |
|-----------|---------|
| **S3 Bucket** | Stores website files (HTML, CSS, JS) |
| **CloudFront** | CDN - caches content at edge locations |
| **OAC** | Signs CloudFront's requests so only this distribution can read the bucket |
| **TLS certificate** | CloudFront's own certificate for `*.cloudfront.net`; ACM is needed only for a custom domain |

---

## Do the Lab (15 minutes)

You need the AWS CLI (v2) signed in to an account where you may create S3 buckets and CloudFront distributions. Check with `aws sts get-caller-identity`.

Pick **one** of the two deployments; they build the same thing. CloudFront takes 3 to 5 minutes to create.

### Option A: CloudFormation

```bash
scripts/deploy.sh
```

The script runs three commands you can also type yourself:

```bash
# 1. Bucket, origin access control, distribution and bucket policy
aws cloudformation deploy --stack-name lab2-static-website --template-file cloudformation/template.yaml

# 2. Upload the site (the bucket name is a stack output)
aws s3 sync website s3://<BucketName>/ --delete

# 3. Read the address
aws cloudformation describe-stacks --stack-name lab2-static-website --query "Stacks[0].Outputs"
```

### Option B: Terraform

```bash
cd terraform
terraform init
terraform apply -var bucket_name=my-site-$(openssl rand -hex 4)   # bucket names are global, so add something random
terraform output website_url
```

Terraform uploads the four website files itself. Details: [terraform/README.md](./terraform/README.md).

### Check it

Open the address. The page comes from CloudFront over HTTPS:

![The website served by CloudFront](screenshots/01-website-over-cloudfront.jpg)

Then prove the four properties that matter:

```bash
URL=https://<your-id>.cloudfront.net
BUCKET=<BucketName>

curl -s -o /dev/null -w "%{http_code}\n" $URL/                                   # 200  the site is up
curl -s -o /dev/null -w "%{http_code}\n" $URL/no-such-page                       # 404  the custom error page
curl -s -o /dev/null -w "%{http_code}\n" https://$BUCKET.s3.amazonaws.com/index.html   # 403  the bucket itself is private
curl -s -o /dev/null -w "%{http_code} %{redirect_url}\n" ${URL/https/http}/      # 301  plain HTTP is sent to HTTPS
```

![The custom 404 page](screenshots/02-custom-404-page.jpg)

In the console, **CloudFront → your distribution → Origins** shows the S3 origin with its origin access control:

![The distribution's S3 origin](screenshots/03-cloudfront-origin.jpg)

### How the bucket stays private

CloudFront signs every request to S3 with **Origin Access Control (OAC)**, and the bucket policy lets in only this one distribution:

```json
{
  "Effect": "Allow",
  "Principal": { "Service": "cloudfront.amazonaws.com" },
  "Action": "s3:GetObject",
  "Resource": "arn:aws:s3:::<bucket>/*",
  "Condition": { "StringEquals": { "AWS:SourceArn": "arn:aws:cloudfront::111122223333:distribution/<distribution-id>" } }
}
```

OAC replaced Origin Access Identity (OAI). You will still see OAI in older material and in exam questions; for anything new, AWS recommends OAC. It also supports buckets encrypted with KMS, which OAI does not.

### Try it yourself

1. Edit `website/index.html`, run `aws s3 sync` again and reload. Still the old page? The edge cached it. Run `aws cloudfront create-invalidation --distribution-id <id> --paths "/*"` and reload.
2. Why does a missing page reach S3 as **403** and not 404? (The distribution may read objects but not list the bucket, so S3 will not confirm whether a key exists. The template maps both codes to `error.html`.)
3. Remove the `Condition` from the bucket policy. What could now read your bucket? (Any CloudFront distribution in any account.)

---

## AWS Best Practices

### Security (Well-Architected)

| Practice | Implementation | Why |
|----------|----------------|-----|
| **Block Public Access** | All 4 settings enabled on S3 | Prevents accidental exposure |
| **Origin Access Control** | CloudFront-only access to S3 | Defense in depth |
| **HTTPS Enforcement** | `redirect-to-https` policy | Data encryption in transit |
| **TLS 1.2+** | CloudFront default | Modern encryption |
| **Least Privilege** | Bucket policy allows only this distribution | Minimal permissions |

### Performance

| Practice | Implementation | Benefit |
|----------|----------------|---------|
| **Edge Caching** | 24h default TTL | Reduced latency |
| **HTTP/2** | Enabled | Multiplexed connections |
| **Compression** | Gzip and Brotli enabled | Smaller payloads |
| **PriceClass_100** | NA + Europe edges | Cost-optimized caching |

### Cost Optimization

| Practice | Implementation | Savings |
|----------|----------------|---------|
| **No idle costs** | Serverless architecture | Pay only for usage |
| **Regional origin** | Single S3 region | No cross-region transfer |
| **Aggressive caching** | Long TTLs | Fewer origin requests |
| **Right-sized price class** | PriceClass_100 | Lower edge costs |

---

## Pricing Breakdown

### AWS Pricing (us-east-1, January 2026)

#### Amazon S3

| Component | Rate | Usage | Monthly Cost |
|-----------|------|-------|--------------|
| Storage (Standard) | $0.023/GB | 0.001 GB | $0.00002 |
| PUT requests | $0.005/1,000 | 10 | $0.00005 |
| GET requests | $0.0004/1,000 | 10,000 | $0.004 |
| **S3 Total** | | | **$0.004** |

#### Amazon CloudFront

| Component | Rate | Usage | Monthly Cost |
|-----------|------|-------|--------------|
| Data Transfer (first 10TB) | $0.085/GB | 1 GB | $0.085 |
| HTTPS Requests (first 10M) | $0.01/10,000 | 100,000 | $0.10 |
| **CloudFront Total** | | | **$0.185** |

#### Free Components

| Component | Cost |
|-----------|------|
| Origin Access Control | FREE |
| ACM SSL Certificate | FREE |
| CloudFront SSL | FREE |

### Total Monthly Cost

| Traffic Level | Estimated Cost |
|---------------|----------------|
| **Low** (1K visits) | ~$0.02 |
| **Medium** (10K visits) | ~$0.20 |
| **High** (100K visits) | ~$2.00 |

> **AWS Free Tier**: 50GB CloudFront transfer + 2M requests/month for 12 months

---

## Cleanup

Use the same tool you deployed with. Deleting a distribution takes a few minutes.

```bash
# CloudFormation
scripts/destroy.sh

# Terraform
cd terraform && terraform destroy -var bucket_name=<the name you used>
```

---

## Quick Reference

### Files Structure

```
website/
├── index.html      # Main page
├── error.html      # 404 error page
├── css/
│   └── style.css   # Styles
└── js/
    └── main.js     # Scripts
```

### Key Commands

```bash
# Check distribution status
aws cloudfront get-distribution --id $CF_ID --query 'Distribution.Status'

# Invalidate cache (after updates)
aws cloudfront create-invalidation --distribution-id $CF_ID --paths "/*"

# View S3 bucket contents
aws s3 ls s3://$BUCKET_NAME/

# Sync local changes
aws s3 sync ./website/ s3://$BUCKET_NAME/
```

### Troubleshooting

| Issue | Solution |
|-------|----------|
| 403 Forbidden | Check the bucket policy names this distribution's ARN |
| Site not updating | Create CloudFront invalidation |
| Mixed content warnings | Ensure all assets use HTTPS |
| Slow first load | Normal - edge cache is cold |

---

## Summary

| What | Details |
|------|---------|
| **Architecture** | S3 + CloudFront + OAC |
| **Security** | Private bucket, HTTPS only, OAC |
| **Performance** | Global CDN, HTTP/2, compression |
| **Cost** | ~$0.02-0.20/month |
| **Deployment Time** | ~15 minutes |

---

---

**Don't just read—build.** Deploy this lab, experiment with cache invalidation, test different TTL configurations, and develop a practical understanding of serverless static hosting that powers millions of production websites.

---

## License

MIT License - Free to use for learning and commercial projects.

---

Created by **[Shashank Chinchli](https://www.linkedin.com/in/shashankk/)** ([GitHub: schinchli](https://github.com/schinchli)), an AWS Solutions Architect and Golden Jacket Holder, as part of the *Architecting on AWS Hands-on Labs Series*.

**Last Updated**: January 2026
