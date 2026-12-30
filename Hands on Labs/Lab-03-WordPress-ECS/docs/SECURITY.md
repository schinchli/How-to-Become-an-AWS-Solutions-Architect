# WordPress on ECS Security Guide: Protections and Gaps

[Lab 3](../README.md) is a learning environment, not a production site. This page lists the protection its CloudFormation template really creates, what is missing, and how to close the gaps.

## What the Lab Already Does

| Protection | How |
|------------|-----|
| Only the load balancer can reach WordPress | The task's security group accepts port 80 from the load balancer's security group and nothing else |
| MySQL is not exposed | It listens inside the task, and no security group rule opens its port |
| No password in the template | AWS Secrets Manager generates it and ECS passes it to the containers |
| Narrow access to the secret | The execution role can read that one secret, plus the AWS managed policy for pulling images and writing logs |
| Logs for both containers | CloudWatch Logs, kept for 7 days |

## What It Leaves Out

| Gap | Risk | Fix |
|-----|------|-----|
| Plain HTTP | Logins travel unencrypted, so do not use a real password | An AWS Certificate Manager certificate on the load balancer, or CloudFront in front of it |
| No web firewall | Common web attacks and login guessing are not filtered | AWS WAF with managed rules and a rate limit |
| The task has a public IP | Safe only while its security group stays strict | Private subnets with a NAT gateway or VPC endpoints |
| WordPress signs in to MySQL as root | A WordPress flaw exposes the whole database | A separate database user limited to one database |
| Database inside the task | No backups, and data is lost when the task stops | Amazon RDS with encryption and automated backups |
| Open installer | Whoever opens the address first can claim the site | Finish the install straight away, or restrict the load balancer to your own IP address |

## Restrict the Load Balancer to CloudFront

If you add a CloudFront distribution, stop visitors from going around it. Set `ALB_SG_ID` to the load balancer's security group, then run:

```bash
PREFIX_LIST_ID=$(aws ec2 describe-managed-prefix-lists \
  --filters "Name=prefix-list-name,Values=com.amazonaws.global.cloudfront.origin-facing" \
  --query "PrefixLists[0].PrefixListId" --output text)

# Allow CloudFront first, then remove public access
aws ec2 authorize-security-group-ingress --group-id "$ALB_SG_ID" \
  --ip-permissions "IpProtocol=tcp,FromPort=80,ToPort=80,PrefixListIds=[{PrefixListId=$PREFIX_LIST_ID}]"
aws ec2 revoke-security-group-ingress --group-id "$ALB_SG_ID" \
  --protocol tcp --port 80 --cidr 0.0.0.0/0
```

The prefix list covers every CloudFront distribution, not only yours. To accept traffic from yours alone, also have CloudFront send a secret header and check it in a load balancer rule.

## Before You Call It Production

- [ ] HTTPS everywhere, with HTTP redirected
- [ ] AWS WAF attached, and its blocked requests reviewed
- [ ] Database on Amazon RDS in private subnets, with a restore you have tested
- [ ] WordPress, themes, plugins and container images updated on a schedule
- [ ] Amazon ECR image scanning turned on for images you store
- [ ] AWS CloudTrail and Amazon GuardDuty enabled in the account
- [ ] Alarms on unhealthy targets and on 5xx errors

## AWS Security Documentation

- [Security in Amazon ECS](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/security.html)
- [Security in Amazon CloudFront](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/security.html)
- [Restrict access to Application Load Balancers](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/restrict-access-to-load-balancer.html)
- [Security in AWS WAF](https://docs.aws.amazon.com/waf/latest/developerguide/security.html)
- [AWS Well-Architected security pillar](https://docs.aws.amazon.com/wellarchitected/latest/security-pillar/welcome.html)
