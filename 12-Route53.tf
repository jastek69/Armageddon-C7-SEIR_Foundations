# Description: Route53 records for CloudFront (ALB record retired).
# Previously: apex ALB alias. Now: apex + app subdomain -> CloudFront distribution.
# Note: If you ever switch back to ALB, restore an ALB alias record here.


data "aws_route53_zone" "main-taaops" {
   
  name         = "jastek.click"  # The domain name you want to look up
  private_zone = false
}


# Explanation: DNS now points to CloudFront — nobody should ever see the ALB again.
resource "aws_route53_record" "taaops_apex_to_cf01" {
  zone_id = data.aws_route53_zone.main-taaops.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.galactus_cf01.domain_name
    zone_id                = aws_cloudfront_distribution.galactus_cf01.hosted_zone_id
    evaluate_target_health = false
  }
}

# IPv6 alias for apex -> CloudFront
resource "aws_route53_record" "taaops_apex_to_cf01_aaaa" {
  zone_id = data.aws_route53_zone.main-taaops.zone_id
  name    = var.domain_name
  type    = "AAAA"

  alias {
    name                   = aws_cloudfront_distribution.galactus_cf01.domain_name
    zone_id                = aws_cloudfront_distribution.galactus_cf01.hosted_zone_id
    evaluate_target_health = false
  }
}

# Explanation: app.taaops.com also points to CloudFront — same doorway, different sign.
resource "aws_route53_record" "taaops_app_to_cf01" {
  zone_id = data.aws_route53_zone.main-taaops.zone_id
  name    = "${var.app_subdomain}.${var.domain_name}"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.galactus_cf01.domain_name
    zone_id                = aws_cloudfront_distribution.galactus_cf01.hosted_zone_id
    evaluate_target_health = false
  }
}

# IPv6 alias for app subdomain -> CloudFront
resource "aws_route53_record" "taaops_app_to_cf01_aaaa" {
  zone_id = data.aws_route53_zone.main-taaops.zone_id
  name    = "${var.app_subdomain}.${var.domain_name}"
  type    = "AAAA"

  alias {
    name                   = aws_cloudfront_distribution.galactus_cf01.domain_name
    zone_id                = aws_cloudfront_distribution.galactus_cf01.hosted_zone_id
    evaluate_target_health = false
  }
}

# Explanation: Dedicated ALB origin hostname used only by CloudFront (origin TLS must match this name).
resource "aws_route53_record" "taaops_origin_to_alb01" {
  zone_id = data.aws_route53_zone.main-taaops.zone_id
  name    = "${var.alb_origin_subdomain}.${var.domain_name}"
  type    = "A"

  alias {
    name                   = aws_lb.taaops_lb01.dns_name
    zone_id                = aws_lb.taaops_lb01.zone_id
    evaluate_target_health = false
  }
}
