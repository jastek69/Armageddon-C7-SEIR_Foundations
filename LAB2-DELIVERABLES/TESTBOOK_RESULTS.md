# TESTBOOK RESULTS

## Pre-step Outputs (Terraform)
- ALB_DNS_NAME: taaops-load-balancer-1940885000.us-west-2.elb.amazonaws.com
- DISTRIBUTION_ID: E1B1H41XMRI4R5
- CloudFront Domain: d1w5uclskrcusd.cloudfront.net
- WEB_ACL_ID: 99d6a81b-5e9f-4e12-a5d5-d728ae4eafc8
- DOMAIN_NAME: jastek.click
- APP_DOMAIN: app.jastek.click

## 1) VPC only reachable via CloudFront
- Direct ALB access fails
Command: curl -I https://taaops-load-balancer-1940885000.us-west-2.elb.amazonaws.com
Result: curl: (35) schannel: failed to receive handshake, SSL/TLS connection failed
Status: PASS (expected failure)



- CloudFront access succeeds (app domain)
Command: curl -I https://app.jastek.click
Result:
HTTP/1.1 200 OK
Content-Type: text/html; charset=utf-8
Content-Length: 114
Connection: keep-alive
Date: Fri, 06 Feb 2026 22:27:31 GMT
Server: Werkzeug/3.1.5 Python/3.9.25
X-Cache: Miss from cloudfront
Via: 1.1 f96503dd698abb96689f6023391729a4.cloudfront.net (CloudFront)
X-Amz-Cf-Pop: LAX54-P11
X-Amz-Cf-Id: HFzR0w6-PXkb2_bzvG3cf0_sPda1H4h4hyl9NBOjvGvJ9yc_CPj7cw==
Status: PASS

- CloudFront access succeeds (apex domain)
Command: curl -I https://jastek.click
Result:
HTTP/1.1 200 OK
Content-Type: text/html; charset=utf-8
Content-Length: 114
Connection: keep-alive
Date: Fri, 06 Feb 2026 22:31:56 GMT
Server: Werkzeug/3.1.5 Python/3.9.25
X-Cache: Miss from cloudfront
Via: 1.1 decdbca6d1c29900b3f7901d2e2bc954.cloudfront.net (CloudFront)
X-Amz-Cf-Pop: LAX54-P11
X-Amz-Cf-Id: -wVYKOlzTzr2fPtlsUcFR_BAVvJSjbv9Qw29eyQfgchypazfDGWV0Q==
Status: PASS

## 2) WAF moved to CloudFront
- Get CloudFront WAF (us-east-1)
Command: aws wafv2 get-web-acl --name taaops-cf-waf01 --scope CLOUDFRONT --id 99d6a81b-5e9f-4e12-a5d5-d728ae4eafc8 --region us-east-1
Result: WebACL ARN arn:aws:wafv2:us-east-1:015195098145:global/webacl/taaops-cf-waf01/99d6a81b-5e9f-4e12-a5d5-d728ae4eafc8
Status: PASS

- Confirm distribution references WAF
Command: aws cloudfront get-distribution --id E1B1H41XMRI4R5 --query 'Distribution.DistributionConfig.WebACLId'
Result: arn:aws:wafv2:us-east-1:015195098145:global/webacl/taaops-cf-waf01/99d6a81b-5e9f-4e12-a5d5-d728ae4eafc8
Status: PASS

## 3) DNS points to CloudFront
Command: nslookup -type=A jastek.click
Result: DNS request timed out (server 192.168.1.1)
Status: INCONCLUSIVE (local DNS timeout)

Command: nslookup -type=A app.jastek.click
Result: DNS request timed out (server 192.168.1.1)
Status: INCONCLUSIVE (local DNS timeout)

Command: nslookup -type=A jastek.click 8.8.8.8
Result: DNS request timed out (server 8.8.8.8)
Status: INCONCLUSIVE (external DNS timeout)

Command: nslookup -type=A app.jastek.click 8.8.8.8
Result: DNS request timed out (server 8.8.8.8)
Status: INCONCLUSIVE (external DNS timeout)

## 4) Safe Caching (headers + evidence)
Command: curl -i https://jastek.click/static/index.html | sed -n '1,30p'
Result: curl: (6) Could not resolve host: jastek.click
Status: INCONCLUSIVE (DNS resolution failure)

## 4) Safe Caching (headers + evidence)
Command: curl -i https://d1w5uclskrcusd.cloudfront.net/static/index.html | sed -n '1,30p'
Result: HTTP/1.1 404 Not Found; X-Cache: Error from cloudfront; Cache-Control: public, max-age=86400, immutable
Status: FAIL (static path missing at origin)

Command: curl -i https://app.jastek.click/static/index.html | sed -n '1,30p'
Result: HTTP/1.1 404 Not Found; X-Cache: Error from cloudfront; Age: 8; Cache-Control: public, max-age=86400, immutable
Status: FAIL (static path missing at origin)

- Static file sanity (example.txt)
Command: curl -I https://app.jastek.click/static/example.txt | head -n 20 (first)
Result: HTTP/1.1 200 OK; X-Cache: Miss from cloudfront; Cache-Control: public, max-age=86400, immutable
Command: curl -I https://app.jastek.click/static/example.txt | head -n 20 (second)
Result: HTTP/1.1 200 OK; X-Cache: Miss from cloudfront; Cache-Control: public, max-age=86400, immutable
Status: FAIL (expected Hit/RefreshHit on second request)
Note: ETag/Last-Modified changed between requests, suggesting file is being rewritten; cache never stabilizes.

## 4) Safe Caching (headers + evidence) - RETEST
Command: curl -i https://app.jastek.click/static/index.html | sed -n '1,30p'
Result: HTTP/1.1 200 OK; Cache-Control: public, max-age=86400, immutable; X-Cache: Miss from cloudfront
Status: PASS (Cache-Control present)

Command: curl -I https://app.jastek.click/static/example.txt | head -n 20 (first)
Result: HTTP/1.1 200 OK; X-Cache: Miss from cloudfront; Cache-Control: public, max-age=86400, immutable
Command: curl -I https://app.jastek.click/static/example.txt | head -n 20 (second)
Result: HTTP/1.1 200 OK; X-Cache: Miss from cloudfront; Cache-Control: public, max-age=86400, immutable
Status: FAIL (expected Hit/RefreshHit on second request)
Note: ETag/Last-Modified changed between requests; likely different origin instances or file rewritten.

## 4) Safe Caching (headers + evidence) - FINAL
Command: curl -i https://app.jastek.click/static/index.html | sed -n '1,30p'
Result: HTTP/1.1 200 OK; Cache-Control: public, max-age=86400, immutable; X-Cache: Miss from cloudfront
Status: PASS (Cache-Control present)

Command: curl -I https://app.jastek.click/static/example.txt | head -n 20 (first)
Result: HTTP/1.1 200 OK; X-Cache: Miss from cloudfront; ETag stable; Last-Modified: Sat, 07 Feb 2026 00:00:00 GMT
Command: curl -I https://app.jastek.click/static/example.txt | head -n 20 (second)
Result: HTTP/1.1 200 OK; X-Cache: RefreshHit from cloudfront
Status: PASS (RefreshHit on second request)

## 5) Break-glass invalidation (CLI)
- Create invalidation (single path)
Command: aws cloudfront create-invalidation --distribution-id E1B1H41XMRI4R5 --paths "/static/index.html"
Result: InvalidArgument: invalid invalidation paths
Status: FAIL

- Create invalidation (wildcard path)
Command: aws cloudfront create-invalidation --distribution-id E1B1H41XMRI4R5 --paths "/static/*"
Result: Invalidation Id IAN0BCLUX27450FOWZBVVMZFOA; Status InProgress; CreateTime 2026-02-07T01:14:02.153000+00:00
Status: PASS

- Create invalidation (single path) - retries
Command: aws cloudfront create-invalidation --distribution-id E1B1H41XMRI4R5 --paths /static/index.html
Result: InvalidArgument (invalid invalidation paths)
Status: FAIL

- Create invalidation (single path) - single quotes
Command: aws cloudfront create-invalidation --distribution-id E1B1H41XMRI4R5 --paths '/static/index.html'
Result: InvalidArgument (invalid invalidation paths)
Status: FAIL

- Create invalidation (batch file)
Command: aws cloudfront create-invalidation --invalidation-batch file://c:/temp/invalidation.json
Result: InvalidArgument (caller reference reused: manual-1770427404)
Status: FAIL

- Create invalidation (single path) - batch file success
Command: aws cloudfront create-invalidation --invalidation-batch file://c:/temp/invalidation.json
Result: Invalidation Id I68HO5C5E9C8NY1OF74YI48G2I; Status InProgress; CreateTime 2026-02-07T01:24:23.463000+00:00
Status: PASS

- Track invalidation completion (single path)
Command: aws cloudfront get-invalidation --distribution-id E1B1H41XMRI4R5 --id I68HO5C5E9C8NY1OF74YI48G2I
Result: Status Completed
Status: PASS

- Track invalidation completion (wildcard)
Command: aws cloudfront get-invalidation --distribution-id E1B1H41XMRI4R5 --id IAN0BCLUX27450FOWZBVVMZFOA
Result: Status Completed
Status: PASS

## 6) Correctness proof (cache before/after)
- Before invalidation (attempt 1)
Command: curl -i https://app.jastek.click/static/index.html | sed -n '1,30p'
Result: curl: (6) Could not resolve host: app.jastek.click
Status: INCONCLUSIVE (DNS failure)

- Before invalidation (attempt 2)
Command: curl -i https://app.jastek.click/static/index.html | sed -n '1,30p'
Result: HTTP/1.1 200 OK; X-Cache: Miss from cloudfront
Status: PARTIAL (expected Hit/RefreshHit on second request)

- Before invalidation (retry - success)
Command: curl -i https://app.jastek.click/static/index.html | sed -n '1,30p' (1)
Result: HTTP/1.1 200 OK; X-Cache: RefreshHit from cloudfront
Command: curl -i https://app.jastek.click/static/index.html | sed -n '1,30p' (2)
Result: HTTP/1.1 200 OK; X-Cache: RefreshHit from cloudfront
Status: PASS (RefreshHit observed)

- Before invalidation (retry - unstable origin)
Command: curl -i https://app.jastek.click/static/index.html | sed -n '1,30p' (1)
Result: HTTP/1.1 200 OK; X-Cache: Miss from cloudfront; ETag 1770423540...; Last-Modified 00:19:00
Command: curl -i https://app.jastek.click/static/index.html | sed -n '1,30p' (2)
Result: HTTP/1.1 200 OK; X-Cache: Miss from cloudfront; ETag 1770423213...; Last-Modified 00:13:33
Status: FAIL (origin content differs between instances; cache never stabilizes)

## Note on Static Cache Tests
- Static cache tests require consistent content across instances. We now pin `Last-Modified` by setting a fixed mtime for `/opt/rdsapp/static/index.html` and `/opt/rdsapp/static/example.txt` in `scripts/user_data.sh`.
- If you intentionally update static content, update the file contents and bump the fixed timestamp (or invalidate the path) so CloudFront recognizes the change.
- Before invalidation (post-mtime fix)
Command: curl -i https://app.jastek.click/static/index.html | sed -n '1,30p' (1)
Result: HTTP/1.1 200 OK; X-Cache: Miss from cloudfront; ETag 1770422400.0-2316...; Last-Modified 00:00:00
Command: curl -i https://app.jastek.click/static/index.html | sed -n '1,30p' (2)
Result: HTTP/1.1 200 OK; X-Cache: Miss from cloudfront; ETag 1770422400.0-2318...; Last-Modified 00:00:00
Status: FAIL (content length/ETag differ between instances; cache still not stabilizing)

- Static image cache sanity (placeholder.png)
Command: curl -I https://app.jastek.click/static/placeholder.png | head -n 20 (first)
Result: HTTP/1.1 200 OK; X-Cache: Miss from cloudfront; Cache-Control: public, max-age=86400, immutable
Command: curl -I https://app.jastek.click/static/placeholder.png | head -n 20 (second)
Result: HTTP/1.1 200 OK; X-Cache: Miss from cloudfront; Cache-Control: public, max-age=86400, immutable
Status: FAIL (expected Hit/RefreshHit on second request)

- Static image cache sanity (placeholder.png) - retry
Command: curl -I https://app.jastek.click/static/placeholder.png | head -n 20 (first)
Result: HTTP/1.1 200 OK; X-Cache: Miss from cloudfront
Command: curl -I https://app.jastek.click/static/placeholder.png | head -n 20 (second)
Result: HTTP/1.1 200 OK; X-Cache: RefreshHit from cloudfront
Status: PASS (RefreshHit observed)

## 6) Correctness proof (cache before/after) - static placeholder.png
- Before invalidation (two requests)
Command: curl -I https://app.jastek.click/static/placeholder.png | head -n 20 (1)
Result: HTTP/1.1 200 OK; X-Cache: RefreshHit from cloudfront
Command: curl -I https://app.jastek.click/static/placeholder.png | head -n 20 (2)
Result: HTTP/1.1 200 OK; X-Cache: RefreshHit from cloudfront
Status: PASS (cached object confirmed)

- Create invalidation (static placeholder.png)
Command: aws cloudfront create-invalidation --distribution-id E1B1H41XMRI4R5 --paths '/static/placeholder.png'
Result: InvalidArgument (invalid invalidation paths)
Status: FAIL

- Placeholder.png cache check (no invalidation yet)
Command: curl -I https://app.jastek.click/static/placeholder.png | head -n 20
Result: HTTP/1.1 200 OK; X-Cache: RefreshHit from cloudfront
Status: PASS (cached)

- Invalidation (static placeholder.png)
Command: aws cloudfront create-invalidation --distribution-id E1B1H41XMRI4R5 --invalidation-batch file://c:/temp/invalidation.json
Result: Invalidation Id I532FGVH3V9QTDTTUYWPXLOVTJ; Status InProgress; CreateTime 2026-02-07T04:12:08.478000+00:00
Status: PASS

- After invalidation check
Command: curl -I https://app.jastek.click/static/placeholder.png | head -n 20
Result: HTTP/1.1 200 OK; X-Cache: Miss from cloudfront
Status: PASS (cache refreshed after invalidation)

## 7) RefreshHit / Validators
[AWS: Manage how long content stays in the cache (expiration)](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Expiration.html)
RefreshHit means CloudFront had the object cached but its TTL expired, so it sent a conditional request (If-None-Match/If-Modified-Since) to the origin. The origin returned 304 Not Modified, and CloudFront reused the cached body and refreshed the TTL.

Flow for RefreshHit:
1. Revalidation request: CloudFront sends a conditional GET using ETag or Last-Modified.
2. Origin response:
3. Not Modified (304): CloudFront serves the cached body and resets the object age.
4. Modified (200): CloudFront caches the new content and serves it.

Command: curl -i https://app.jastek.click/static/placeholder.png | sed -n '1,30p'
Result: ETag present (1770422400.0-251-3800829208); Last-Modified present (Sat, 07 Feb 2026 00:00:00 GMT)
Status: PASS (validators present)

Note: Step 8 covered by Step 7 RefreshHit evidence (non-miss confirmed).

## 9) Injection B — Why won't my change show up?
Explanation:
CloudFront serves cached objects based on validators (ETag/Last-Modified). If the origin returns the same validators after you edit content, CloudFront will treat it as unchanged and reuse the cached body, so users keep seeing the old version. This often happens when files are rewritten with identical mtime/ETag or when validators are forced to a fixed value.

Fix choice:
| Fix | When appropriate |
| --- | --- |
| Update ETag | Correct fix when content changes; ensure validators reflect new content |
| Update Last-Modified | Acceptable if ETag not used; bump mtime to reflect new content |
| Invalidate object | Emergency only; use sparingly to force refresh |
| Increase TTL | Only if content truly stable; not a fix for stale content |

## 10) Invalidation vs Versioned Filenames
[AWS: Invalidate files (remove from edge caches)](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Invalidation.html)
[AWS: CloudFront Pricing](https://aws.amazon.com/cloudfront/pricing/)
If you need to remove a file from CloudFront edge caches before it expires, you can either:
- Invalidate the file from edge caches. The next time a viewer requests it, CloudFront fetches the latest version from the origin.
- Use file versioning (a different filename) to serve a new version.

If you update files frequently, AWS recommends using versioned filenames because:
- Versioning ensures users get the new file even if they or a proxy still cache the old one (invalidations don’t clear those caches).
- CloudFront access logs include filenames, so versioning makes change analysis easier.
- Versioning enables serving different versions to different users.
- Versioning simplifies roll-forward/rollback.
- Versioning is less expensive; you pay for transfer/storage of new versions but avoid invalidation charges.

Choice table (invalidate vs versioned filenames):
| Option | When to use | Pros | Cons |
| --- | --- | --- | --- |
| Invalidate | One-off urgent removal of cached content | Immediate edge cache refresh | Does not clear browser/proxy caches; can incur invalidation fees |
| Versioned filenames | Frequent updates | Works even with client/proxy caches; easier log analysis; supports rollback | Requires changing references to new filenames |

## 11) Log interpretation (advanced)
- CloudFront logging config enabled
Command: aws cloudfront get-distribution --id E1B1H41XMRI4R5 --query "Distribution.DistributionConfig.Logging"
Result: Enabled true; Bucket taaops-cloudfront-logs-015195098145.s3.amazonaws.com; Prefix cloudfront/
Status: PASS

- CloudFront log delivery check (S3)
Command: aws s3 ls s3://taaops-cloudfront-logs-015195098145/cloudfront/ --recursive | tail -n 5
Result: no output (no log objects yet)
Status: INCONCLUSIVE (logs can take time to appear)

## 13) Additional Python Checks (from ./python)
Note: On Windows Git Bash, use `MSYS2_ARG_CONV_EXCL="*"` with `./python/...` or run in PowerShell to avoid path conversion errors (e.g., `.pythonscript.py`).
- Alarm triage
Command: python .\\python\\galactus_alarm_triage.py
Result: Active alarms: 1; AWS/RDS DatabaseConnections DBInstanceIdentifier=taaops-rds; Reason: no datapoints for 2 periods treated as breaching; Updated: 2026-02-05 00:17:27.950000-08:00
Status: PASS (script ran)

- Origin cloaking verifier
Command: python .\\python\\galactus_origin_cloak_tester.py https://jastek.click https://origin.jastek.click
Result: CloudFront 200; ALB direct None; curl -vk https://origin.jastek.click -> TLS handshake failed (no HTTP response).
Status: PASS (strict SG cloaking blocks direct ALB; expected from public internet)

Origin cloaking via CloudFront managed prefix list (strict SG cloaking):

Note: With strict SG cloaking, the ALB security group only allows CloudFront origin-facing IPs (managed prefix list). DNS resolves to ALB IPs, but direct-to-ALB requests from the public internet fail before HTTP (timeout/TLS handshake). This is expected.

Docs:
- Restrict access to Application Load Balancers (CloudFront)
  https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/restrict-access-to-load-balancer.html
- CloudFront managed prefix list / origin-facing servers
  https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/LocationsOfEdgeServers.html

Follow-up checks (strict cloaking proof):
Command: nslookup origin.jastek.click
Result: resolves to 35.85.210.184, 54.68.98.105

Command: curl -I https://origin.jastek.click
Result: curl: (35) schannel: failed to receive handshake, SSL/TLS connection failed

Command: curl -vk https://origin.jastek.click
Result: TCP connect then TLS handshake failure; no HTTP status returned

Docs (origin cloaking via CloudFront managed prefix list):
- https://aws.amazon.com/blogs/networking-and-content-delivery/limit-access-to-your-origins-using-the-aws-managed-prefix-list-for-amazon-cloudfront/
- https://docs.aws.amazon.com/whitepapers/latest/aws-best-practices-ddos-resiliency/protecting-your-origin-bp1-bp5.html

- CloudFront cache probe
Command: python .\python\galactus_cloudfront_cache_probe.py https://jastek.click/static/example.txt
Result: 3 requests; Status 200; cache-control public, max-age=86400, immutable; x-cache RefreshHit from cloudfront each time
Status: PASS (RefreshHit observed)
Latest run (outputs):
[1] Status 200; x-cache RefreshHit; via 1.1 35cf2d368ade712cbe1c88e37bade95e.cloudfront.net (CloudFront)
[2] Status 200; x-cache RefreshHit; via 1.1 301344113dc05dc15d7b460113c8b8a4.cloudfront.net (CloudFront)
[3] Status 200; x-cache RefreshHit; via 1.1 bb0594f2e9ea1308fed733a4ebfcc102.cloudfront.net (CloudFront)

Note: If you see an initial Miss, it can be due to different CloudFront edges (cold cache). Pin a single edge to prove caching.

Follow-up cache proof (same POP):
Command: curl -I https://jastek.click/static/example.txt | grep -i -E "x-cache|x-amz-cf-pop|age"
Result: X-Cache RefreshHit; X-Amz-Cf-Pop SFO53-P9

- Logs Insights runner
Command: python .\\python\\galactus_logsinsights_runner.py --log-group /aws/ec2/taaops-rds-app --minutes 15 --query "fields @timestamp, @message | sort @timestamp desc | limit 5"
Result: AccessDeniedException: not authorized to perform StartQuery on resources /Program Files/Git/aws/ec2/taaops-rds-app
Status: FAIL (permissions or log group path issue)

- Logs Insights runner (retry)
Command: MSYS2_ARG_CONV_EXCL="*" python ./python/galactus_logsinsights_runner.py --log-group /aws/ec2/rdsapp --minutes 15 --query "fields @timestamp, @message | sort @timestamp desc | limit 5"
Result: no output (query returned 0 rows)
Status: PASS (script ran; no recent log rows)

- Secret drift checker
Command: MSYS2_ARG_CONV_EXCL="*" SSM_PATH=/lab/db/ SECRET_ID=taaops/rds/mysql python ./python/galactus_secret_drift_checker.py
Result: ValidationException: parameter name must begin with "/" (SSM_PATH parsing failed in Git Bash)
Status: FAIL (env/path parsing issue; rerun in PowerShell)

- Secret drift checker (PowerShell)
Command: python .\\python\\galactus_secret_drift_checker.py
Result: DRIFT endpoint SSM=taaops-rds.cfqumkgmmcja.us-west-2.rds.amazonaws.com SECRET=taaops-aurora-cluster.cluster-cfqumkgmmcja.us-west-2.rds.amazonaws.com; OK port; DRIFT dbname SSM=labdb SECRET=taa2db; OK username
Status: FAIL (drift detected)

- Secret drift checker (after SSM updates)
Command: python .\\python\\galactus_secret_drift_checker.py
Result: OK endpoint; OK port; OK dbname; OK username
Status: PASS (no drift)

- WAF block spike detector
Command: python .\\python\\galactus_waf_block_spike_detector.py
Result: Last 10 min BLOCKS: 0, Previous 10 min: 0; No significant spike.
Status: PASS

- Cost guardrail estimator (CloudFront invalidations)
Command: python .\\python\\galactus_cost_guardrail_estimator.py --dist-id "E1B1H41XMRI4R5"
Result: Recent invalidations: 5 (I532FGVH3V9QTDTTUYWPXLOVTJ, I68HO5C5E9C8NY1OF74YI48G2I, I63T210F1GV9XKQLEC03G2XCSQ, IAN0BCLUX27450FOWZBVVMZFOA, IUV8MJTSZG0ANDFXLTLOL0NL4); all Completed
Status: PASS

## Gate Check (run_all_gates_l2.sh)
Command (Git Bash):
ORIGIN_REGION="$(terraform output -raw origin_region)" \
CF_DISTRIBUTION_ID="$(terraform output -raw cloudfront_distribution_id)" \
DOMAIN_NAME="$(terraform output -raw domain_name)" \
ROUTE53_ZONE_ID="$(terraform output -raw route53_zone_id)" \
ACM_CERT_ARN="$(terraform output -raw cloudfront_acm_cert_arn)" \
WAF_WEB_ACL_ARN="$(terraform output -raw waf_web_acl_arn)" \
LOG_BUCKET="$(terraform output -raw cloudfront_logs_bucket)" \
ORIGIN_SG_ID="$(terraform output -raw origin_sg_id)" \
bash ./python/run_all_gates_l2.sh

Result: badge.txt = YELLOW; status = PASS (warnings only)
Explanation:
- CloudFront logs bucket warning was due to string formatting; gate now normalizes bucket strings to avoid false diffs.
- Origin SG warning happens when using CloudFront managed prefix list; sources are in PrefixListIds, not IpRanges/UserIdGroupPairs. Gate now detects PrefixListIds and marks PASS.

Final gate run:
Result: badge.txt = GREEN; status = PASS (no warnings, no failures)


## 12) Auto-IR tie-in (bonus)
Command: aws s3 ls "s3://$REPORT_BUCKET/reports/" --region us-west-2
Result: no reports found yet
Status: N/A (no Auto-IR report to review)


