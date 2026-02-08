# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_distribution
# Explanation: CloudFront is the only public doorway taaops stands behind it with private infrastructure.

resource "aws_cloudfront_distribution" "galactus_cf01" {
  enabled         = true
  is_ipv6_enabled = true
  comment         = "${var.project_name}-cf01"

  logging_config {
    bucket          = aws_s3_bucket.cloudfront_logs.bucket_domain_name
    prefix          = "cloudfront/"
    include_cookies = false
  }

  origin {
    origin_id   = "${var.project_name}-alb-origin01"
    # Explanation: Use a dedicated origin hostname so TLS matches the ALB cert.
    domain_name = local.alb_origin_fqdn

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }

    # Explanation: CloudFront provides secret to the ALB only trusts this.
    custom_header {
      name  = "X-Galactus-Code"
      value = random_password.galactus_origin_header_value01.result
    }
  }

    ##############################################################
    #6) Patch your CloudFront distribution behaviors
    # https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_distribution
   #############################################################
  default_cache_behavior {
    target_origin_id       = "${var.project_name}-alb-origin01"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods  = ["GET", "HEAD"]

    cache_policy_id          = data.aws_cloudfront_cache_policy.galactus_caching_disabled01.id
    origin_request_policy_id = data.aws_cloudfront_origin_request_policy.galactus_orp_all_viewer_except_host01.id

  }


# Explanation: Static behavior is the speed lane - Galactus caches it hard for performance.
ordered_cache_behavior {
  path_pattern           = "/static/*"
  target_origin_id       = "${var.project_name}-alb-origin01"
  viewer_protocol_policy = "redirect-to-https"

  allowed_methods = ["GET","HEAD","OPTIONS"]
  cached_methods  = ["GET","HEAD"]

  cache_policy_id            = aws_cloudfront_cache_policy.galactus_cache_static01.id
  origin_request_policy_id   = aws_cloudfront_origin_request_policy.galactus_orp_static01.id
  response_headers_policy_id = aws_cloudfront_response_headers_policy.galactus_rsp_static01.id
 }
  


# Explanation: Public feed is cacheable—but only if the origin explicitly says so.
ordered_cache_behavior {
  path_pattern           = "/api/public-feed"
  target_origin_id       = "${var.project_name}-alb-origin01"
  viewer_protocol_policy = "redirect-to-https"

  allowed_methods = ["GET","HEAD","OPTIONS"]
  cached_methods  = ["GET","HEAD"]

  cache_policy_id          = data.aws_cloudfront_cache_policy.galactus_use_origin_cache_headers01.id
  origin_request_policy_id = data.aws_cloudfront_origin_request_policy.galactus_orp_all_viewer_except_host01.id
}

# Explanation: Everything else under /api is dangerous by default— Galactus disables caching until proven safe.
ordered_cache_behavior {
  path_pattern           = "/api/*"
  target_origin_id       = "${var.project_name}-alb-origin01"
  viewer_protocol_policy = "redirect-to-https"

  allowed_methods = ["GET","HEAD","OPTIONS","PUT","POST","PATCH","DELETE"]
  cached_methods  = ["GET","HEAD"]

  cache_policy_id          = data.aws_cloudfront_cache_policy.galactus_caching_disabled01.id
  origin_request_policy_id = data.aws_cloudfront_origin_request_policy.galactus_orp_all_viewer_except_host01.id
}


  # Explanation: Attach WAF at the edge — now WAF moved to CloudFront.
  # Note: CloudFront WAF must be created in us-east-1.
  web_acl_id = aws_wafv2_web_acl.taaops_cf_waf01.arn

  # TODO: Set aliases for taaops.com and app.taaops.com
  aliases = [
    var.domain_name,
    "${var.app_subdomain}.${var.domain_name}"
  ]

  # TODO: Use ACM cert in us-east-1 for CloudFront
  viewer_certificate {
    acm_certificate_arn      = local.cloudfront_acm_cert_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }
}

###################################################################################
# CloudFront ACM certificate (us-east-1) + DNS validation
###################################################################################

resource "aws_acm_certificate" "cloudfront" {
  provider                  = aws.us-east-1
  count                     = var.cloudfront_acm_cert_arn == "" ? 1 : 0
  domain_name               = var.domain_name
  subject_alternative_names = ["${var.app_subdomain}.${var.domain_name}"]
  validation_method         = var.certificate_validation_method
}

resource "aws_route53_record" "cloudfront_cert_validation" {
  for_each = var.cloudfront_acm_cert_arn == "" ? {
    for dvo in aws_acm_certificate.cloudfront[0].domain_validation_options :
    dvo.domain_name => dvo
  } : {}

  zone_id = data.aws_route53_zone.main-taaops.zone_id
  name    = each.value.resource_record_name
  type    = each.value.resource_record_type
  records = [each.value.resource_record_value]
  ttl     = 300
}

resource "aws_acm_certificate_validation" "cloudfront" {
  provider                = aws.us-east-1
  count                   = var.cloudfront_acm_cert_arn == "" ? 1 : 0
  certificate_arn         = aws_acm_certificate.cloudfront[0].arn
  validation_record_fqdns = [for r in aws_route53_record.cloudfront_cert_validation : r.fqdn]
}

##########################################################################################
# ORIGIN CLOAKING
# Explanation: Galactus only opens the Taa hangar to CloudFront - Destroyer armor destroys all others.
# https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/locations-and-prefix-lists.html
#############################################################################################

# Origin Facing data: galactus_cf_origin_facing01
# located in 98-data.tf: data "aws_ec2_managed_prefix_list" "galactus_cf_origin_facing01"


# Explanation: Only CloudFront origin-facing IPs may speak to the ALB - direct-to-ALB attacks die here.

resource "aws_security_group_rule" "galactus_alb_ingress_cf44301" {
  type              = "ingress"
  security_group_id = aws_security_group.taaops_alb01_sg443.id
  # Single rule to cover both HTTP(80) and HTTPS(443) from CloudFront origin-facing IPs.
  from_port         = 80
  to_port           = 443
  protocol          = "tcp"

  prefix_list_ids = [
    data.aws_ec2_managed_prefix_list.galactus_cf_origin_facing01.id
  ]
}



# Explanation: This is Galactus’s secret handshake” if the header isn’t present, You Shall Not Pass
resource "random_password" "galactus_origin_header_value01" {
  length  = 32
  special = false
}



# Explanation: ALB checks for Galactus’s secret code — You Shall Not Pass
resource "aws_lb_listener_rule" "galactus_require_origin_header01" {
  listener_arn = aws_lb_listener.taaops-https.arn
  priority     = 10

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.taaops_lb_tg80.arn
  }

  condition {
    http_header {
      http_header_name = "X-Galactus-Code"
      values           = [random_password.galactus_origin_header_value01.result]
    }
  }
}

# Explanation: If you don't know the code, you get a 403 — You Shall Not Pass
resource "aws_lb_listener_rule" "galactus_default_block01" {
  listener_arn = aws_lb_listener.taaops-https.arn
  priority     = 99

  action {
    type = "fixed-response"
    fixed_response {
      content_type = "text/plain"
      message_body = "Forbidden"
      status_code  = "403"
    }
  }

  condition {
    path_pattern { values = ["*"] }
  }
}

############################################################################################

# CloudFront Route53 records would go in 12-Route53.tf
# using the aws_route53_record resource with aliases to the CloudFront distribution domain name and hosted

###################################################################################

###############################################################################
# CloudFront WAF Shield will go in 14-waf.tf
################################################################################



##############################################################################
# CloudFront Cache Policies
# https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/cache-key-understand-cache-policy.html
# https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/using-managed-cache-policies.html
# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_cache_policy

############################################
# Managed policies (origin-driven + no-cache)
############################################

# Explanation: Honor Cache-Control from origin (default: no caching without origin headers).
data "aws_cloudfront_cache_policy" "galactus_use_origin_cache_headers01" {
  name = "UseOriginCacheControlHeaders"
}

# Explanation: Same idea, but includes query strings in the cache key when needed.
data "aws_cloudfront_cache_policy" "galactus_use_origin_cache_headers_qs01" {
  name = "UseOriginCacheControlHeaders-QueryStrings"
}

# Explanation: Managed cache policy to fully disable caching.
data "aws_cloudfront_cache_policy" "galactus_caching_disabled01" {
  name = "Managed-CachingDisabled"
}

# Explanation: Forward all viewer headers/cookies/query strings (Authorization included).
data "aws_cloudfront_origin_request_policy" "galactus_orp_all_viewer01" {
  name = "Managed-AllViewer"
}

# Explanation: Forward all viewer headers except Host.
data "aws_cloudfront_origin_request_policy" "galactus_orp_all_viewer_except_host01" {
  name = "Managed-AllViewerExceptHostHeader"
}

#################################################
#1) Cache policy for static content (aggressive)
##############################################################

/*
# Explanation: Import default cache policy for static content.
# For example: % terraform import aws_cloudfront_cache_policy.policy 658327ea-f89d-4fab-a63d-7e88639e58f6
import {
  to = aws_cloudfront_cache_policy.policy
  id = "658327ea-f89d-4fab-a63d-7e88639e58f6"
}
*/


# Explanation: Static files - Galactus caches them like hyperfuel for speed.
resource "aws_cloudfront_cache_policy" "galactus_cache_static01" {
  name        = "${var.project_name}-cache-static01"
  comment     = "Aggressive caching for /static/*"
  default_ttl = 86400        # 1 day
  max_ttl     = 31536000     # 1 year
  min_ttl     = 0

  parameters_in_cache_key_and_forwarded_to_origin {
    # Explanation: Static should not vary on cookie — Galactus refuses to cache 10,000 versions of a PNG.
    cookies_config { cookie_behavior = "none" }

    # Explanation: Static should not vary on query strings (unless you do versioning); Can change later.
    query_strings_config { query_string_behavior = "none" }

    # Explanation: Keep headers out of cache key to maximize hit ratio.
    headers_config { header_behavior = "none" }

    enable_accept_encoding_gzip   = true
    enable_accept_encoding_brotli = true
  }
}

############################################################
#2) Cache policy for API (safe default: caching disabled)
##############################################################



/* Disabled: using managed policy CachingDisabled instead.
   NOTE: CloudFront rejects custom cache policies with TTL=0 if headers/cookies/query strings
   are whitelisted in the cache key. Use managed CachingDisabled or set TTL > 0.
# Explanation: APIs are dangerous to cache by accident - Galactus disables caching until proven safe.
resource "aws_cloudfront_cache_policy" "galactus_cache_api_disabled01" {
  name        = "${var.project_name}-cache-api-disabled01"
  comment     = "Disable caching for /api/* by default"
  default_ttl = 0
  max_ttl     = 0
  min_ttl     = 0

  parameters_in_cache_key_and_forwarded_to_origin {
    # Disabled caching requires no headers/cookies/query strings in the cache key.
    cookies_config { cookie_behavior = "none" }
    query_strings_config { query_string_behavior = "none" }
    headers_config { header_behavior = "none" }

    enable_accept_encoding_gzip   = true
    enable_accept_encoding_brotli = true
  }
}
*/

############################################################
# 3) Origin request policy for API (forward what origin needs)
# https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/understanding-how-origin-request-policies-and-cache-policies-work-together.html
# https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/forwarding-and-caching-for-cloudfront-origin-request-policies.html
# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_origin_request_policy
##############################################################


/* Disabled: using managed origin request policies instead.
   NOTE: CloudFront rejects Authorization in origin request policy whitelists.
   Use managed AllViewer/AllViewerExceptHostHeader to forward Authorization safely.
# Explanation: Origins need context - Galactus forwards what the app needs without polluting the cache key.
resource "aws_cloudfront_origin_request_policy" "galactus_orp_api01" {
  name    = "${var.project_name}-orp-api01"
  comment = "Forward necessary values for API calls"

  cookies_config { cookie_behavior = "all" }
  query_strings_config { query_string_behavior = "all" }

  headers_config {
    # Allow all viewer headers to reach the origin (Authorization is included here).
    header_behavior = "allViewer"
  }
}
*/

##################################################################
# 4) Origin request policy for static (minimal)
##############################################################


# Explanation: Static origins need almost nothing - Galactus forwards minimal values for maximum cache sanity.
resource "aws_cloudfront_origin_request_policy" "galactus_orp_static01" {
  name    = "${var.project_name}-orp-static01"
  comment = "Minimal forwarding for static assets"

  cookies_config { cookie_behavior = "none" }
  query_strings_config { query_string_behavior = "none" }
  headers_config { header_behavior = "none" }
}

##############################################################
# 5) Response headers policy (optional but nice)
# https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/working-with-response-headers-policies.html
# https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_response_headers_policy
##############################################################

# Explanation: Make caching intent explicit- Galactus stamps Cache-Control so humans and CDNs agree.
resource "aws_cloudfront_response_headers_policy" "galactus_rsp_static01" {
  name    = "${var.project_name}-rsp-static01"
  comment = "Add explicit Cache-Control for static content"

  custom_headers_config {
    items {
      header   = "Cache-Control"
      override = true
      value    = "public, max-age=86400, immutable"
    }
  }
}



