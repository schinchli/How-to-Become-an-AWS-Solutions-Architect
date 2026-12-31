# -----------------------------------------------------------------------------
# HTTPS: one CloudFront distribution for each platform
# The EKS one appears on the second apply, when the Kubernetes Ingress has made its load balancer.
# -----------------------------------------------------------------------------

resource "aws_cloudfront_distribution" "this" {
  for_each = merge(
    { ec2 = aws_instance.wordpress.public_dns, ecs = aws_lb.ecs.dns_name },
    var.eks_origin == "" ? {} : { eks = var.eks_origin },
  )
  enabled      = true
  comment      = "${var.name} ${each.key}"
  http_version = "http2and3"
  origin {
    origin_id   = "wordpress"
    domain_name = each.value
    custom_origin_config {
      origin_protocol_policy = "http-only"
      http_port              = 80
      https_port             = 443
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }
  default_cache_behavior {
    target_origin_id       = "wordpress"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD", "OPTIONS", "PUT", "PATCH", "POST", "DELETE"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    # Managed policies: no caching, so the platform banner is always live, and all viewer headers plus CloudFront-Forwarded-Proto
    cache_policy_id          = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"
    origin_request_policy_id = "33f36d7e-f396-46d9-90e0-52428a34d9dc"
  }
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }
  viewer_certificate {
    cloudfront_default_certificate = true
  }
}
