# Avizor evaluation corpus for the Terraform AWS Provider.
#
# Every expectation comes from repository history, not from Avizor's output:
#   duplicate          GitHub "Duplicate of #N" markings. Every 5th of the 98 pairs filed since 2025-01-01 whose original
#                      predates the duplicate, in issue order.
#   announcement       What's New URLs linked from maintainer tracking issues, reconciled 30 minutes after the tracker was
#                      filed.
#   announcement-text  The same announcements' headlines as free text, as a differently worded request would arrive.
#   implemented        Announcements reconciled an hour after the PR that closed the tracker merged.
#   related            Trackers whose "Relates" link is a similar but different feature.
#   new                Headlines reconciled a minute before their tracker was filed, when nothing tracked them yet.
#   no-work            SDK release notes that need no provider work.
#   blog               Blog posts linked from provider issues, each mapped by hand to the item the issue tracks.
#   item-tracked       Pulled SDK items whose release commit a maintainer tracker (or PR) with the item's service label
#                      cites, reconciled 30 minutes after the later of the release and the last such tracker. Every
#                      such item in releases from 2025-12-01 to 2026-11-11, except ec2/release-2026-09-04, which only
#                      the bump PR cites. Avizor matches on the same release commit, so these mostly measure precision
#                      on the other candidates, not retrieval.
#   item-new           The same items reconciled a minute before their first tracker was filed, when it was filed
#                      after the release.
#
#   item-no-work       Pulled SDK items that need no provider work.
#   item-gap           Pulled SDK items that need provider work nothing covers yet, from the gap sample (below).
#   item-covered       Pulled SDK items from the gap sample that existing work covers, though no tracker cites the
#                      release commit.
#   item-covered-sample  The covered sample (below): queue state and judged confident candidates.
#   item-partial         Covered items the first partial-state run flagged, outside the covered sample, hand-checked:
#                        partial when some work has no code or issue, covered when the launch's tracker covers it.
#                        AgentCore release-2026-08-06 and Resilience Hub release-2026-05-28 are left out: each has a
#                        release tracker that may cover the flagged work.
#   post-covered       Blog posts from the 2026-11-19 coverage pass with existing issues or PRs: labeled in the pass,
#                      decided as duplicates, or linked from an issue. Covered by an expected candidate as of that day.
#   post-gap           Posts from the same pass with work nothing covered, reconciled before the gap issues were filed
#                      (2026-11-19T19:15Z). They should be open and significant.
#   post-no-work       Posts from the same pass decided as having no Terraform work. They measure significance
#                      precision; a significant one doesn't fail.
#   post-generic-op    Posts with no work covered only through an old operation in the excerpt (#93). They should be
#                      open.
#
# The gap sample: 32 items drafted in a seeded random order (seed 20261112) from items in implemented services with
# the SDK version available and some inferred work, until 30 had no confident existing work. Each was hand-checked
# against provider code at 258e7008847 (2026-11-12) and a GitHub search of issues and PRs.
#
# The covered sample: 30 of the 61 covered items that are not other item cases, in a seeded random order (seed 13),
# hand-checked on 2026-11-13 against provider code at 873712b39f8 and the index. Two (Network Firewall
# release-2026-11-10 and DevOps Agent release-2026-03-30) were first labeled covered and relabeled partial after the
# partial state flagged them; see the design doc.

# Item cases need pulled items: run `avizor pull --since 2025-11-30` first.
#
# same and different judge other candidates Avizor returns with a confident category (anything above "related"): same
# is the same work as the input, such as a second duplicate or the implementing PR; different is not. Judgments come
# from reading the candidate, not from its category. A confident category on different work fails the case. Run
# `avizor eval --format text --unjudged` to list confident candidates that still need a judgment.
#
# Cases with code = true are judged against the checkout as of labeling (provider main at 37436a92a45, 2026-11-12).
#
# as_of defaults to "filed" for issue inputs. Regenerate the duplicate sample only with care: labels must not be
# tuned to Avizor's output.

target = "tfaws"

# --- duplicate

case "dup-40793" {
  input = "40793"
  kind  = "duplicate"
  note  = "[Bug]: RDS Cluster: Changing cluster_identifier forces resource recreation, while AWS Cons"
  expect {
    number   = 38644
    category = "already_tracked"
  }
}

case "dup-41200" {
  input = "41200"
  kind  = "duplicate"
  note  = "[Bug]: aws_autoscaling_schedule should reset StartTime"
  expect {
    number   = 38983
    category = "already_tracked"
  }
  different = [33461, 33460, 32914, 26230, 29213, 29753, 41132, 41169, 18396, 18395, 18098]
  same = [723]
}

case "dup-41552" {
  input = "41552"
  kind  = "duplicate"
  note  = "[Enhancement]: Support Dedicated coordinator nodes in an OpenSearch domain"
  expect {
    number   = 40135
    category = "already_tracked"
  }
  same = [40181]
  different = [35628]
}

case "dup-41782" {
  input = "41782"
  kind  = "duplicate"
  note  = "[Bug]: s3_bucket_lifecycle_configuration warning: filter is required?"
  expect {
    number   = 41710
    category = "already_tracked"
  }
  different = [41462, 31299, 41199, 41126, 41620]
}

case "dup-41973" {
  input = "41973"
  kind  = "duplicate"
  note  = "[Bug]: Invalid Attribute Combination with aws_s3_bucket_lifecycle_configuration"
  expect {
    number   = 41710
    category = "already_tracked"
  }
  same      = [41782]
  different = [41462, 41199, 31299, 41126, 41620]
}

case "dup-42127" {
  input = "42127"
  kind  = "duplicate"
  note  = "SSM Document issue regarding delete: InvalidDocument above 5.1.0 provider version"
  expect {
    number   = 42125
    category = "already_tracked"
  }
}

case "dup-42605" {
  input = "42605"
  kind  = "duplicate"
  note  = "aws_sagemaker_image_version id is based only on name, should rely on version too."
  expect {
    number   = 40597
    category = "previously_considered"
  }
  different = [35931]
}

case "dup-43223" {
  input = "43223"
  kind  = "duplicate"
  note  = "New resource for Security group rule"
  expect {
    number   = 39383
    category = "already_tracked"
  }
}

case "dup-43828" {
  input = "43828"
  kind  = "duplicate"
  note  = "Structured Data Sources For Bedrock Knowledge Bases Through Redshift"
  expect {
    number   = 42850
    category = "already_tracked"
  }
  different = [41241, 41384]
}

case "dup-44751" {
  input = "44751"
  kind  = "duplicate"
  note  = "Add odb_network_arn to aws_route resource and data source"
  expect {
    number   = 44672
    category = "already_tracked"
  }
  different = [39447, 14864, 13888]
}

case "dup-45838" {
  input = "45838"
  kind  = "duplicate"
  note  = "Update aws_datazone_environment_blueprint_configuration to support global_parameters"
  expect {
    number   = 44836
    category = "already_tracked"
  }
  different = [43043, 38345, 38231]
}

case "dup-46606" {
  input = "46606"
  kind  = "duplicate"
  note  = "aws_dynamodb_table fails with Error: all indexes must match a defined attribute. Unmatched"
  expect {
    number   = 46322
    category = "already_tracked"
  }
}

case "dup-47486" {
  input = "47486"
  kind  = "duplicate"
  note  = "`aws_wafv2_web_acl_rule`: `scope_down_statement` does not support complex blocks (`and_sta"
  expect {
    number   = 47022
    category = "already_tracked"
  }
}

case "dup-47987" {
  input = "47987"
  kind  = "duplicate"
  note  = "Add aws_ecs_task_execution 'action' resource like aws_lambda_invoke"
  expect {
    number   = 44688
    category = "already_tracked"
  }
}

case "dup-48354" {
  input = "48354"
  kind  = "duplicate"
  note  = "aws_cloudfront_distribution_tenant fails with managed_certificate_request"
  expect {
    number   = 45987
    category = "already_tracked"
  }
}

case "dup-48760" {
  input = "48760"
  kind  = "duplicate"
  note  = "enhacement: aws_transfer_web_app should support ip_address_type for vpc endpoint"
  expect {
    number   = 48554
    category = "already_tracked"
  }
}

case "dup-49183" {
  input = "49183"
  kind  = "duplicate"
  note  = "[Enhancement]: Implementation of write-only arguments in opensearch_domain"
  expect {
    number   = 43509
    category = "already_tracked"
  }
}

case "dup-49365" {
  input = "49365"
  kind  = "duplicate"
  note  = "Add plan-time size validation for `aws_iam_policy`"
  expect {
    number   = 45533
    category = "already_tracked"
  }
  same      = [14619, 33088]
  different = [46315]
}

case "dup-49894" {
  input = "49894"
  kind  = "duplicate"
  note  = "[Bug] aws_dynamodb_table rejects a valid warm_throughput value when billing_mode is PROVIS"
  expect {
    number   = 47673
    category = "already_tracked"
  }
}

case "dup-50540" {
  input = "50540"
  kind  = "duplicate"
  note  = "It is not possible to change APNS signing key for token-based auth"
  expect {
    number   = 41838
    category = "already_tracked"
  }
}

# --- announcement and announcement-text

case "ann-42864" {
  input = "https://aws.amazon.com/about-aws/whats-new/2025/06/amazon-api-gateway-routing-rules-rest-apis/"
  as_of = "2025-06-04T13:11:54Z"
  kind  = "announcement"
  note  = "API Gateway routing rules for REST APIs"
  expect {
    number   = 42864
    category = "already_tracked"
  }
}

case "ann-text-42864" {
  text  = "Amazon API Gateway now supports routing rules for REST APIs using custom domain names."
  as_of = "2025-06-04T13:11:54Z"
  kind  = "announcement-text"
  expect {
    number   = 42864
    category = "already_tracked"
  }
}

case "ann-43005" {
  input = "https://aws.amazon.com/about-aws/whats-new/2025/06/aws-waf-automatic-application-layer-ddos-protection/"
  as_of = "2025-06-13T14:34:02Z"
  kind  = "announcement"
  note  = "L7 DDoS protections for AWS WAF"
  expect {
    number   = 43005
    category = "already_tracked"
  }
}

case "ann-text-43005" {
  text  = "AWS WAF now supports automatic application layer distributed denial of service (DDoS) protection"
  as_of = "2025-06-13T14:34:02Z"
  kind  = "announcement-text"
  expect {
    number   = 43005
    category = "already_tracked"
  }
}

case "ann-45162" {
  input = "https://aws.amazon.com/about-aws/whats-new/2025/11/amazon-fsx-windows-file-server-resource-manager/"
  as_of = "2025-11-20T16:56:40Z"
  kind  = "announcement"
  note  = "FSx for Windows File Server File Server Resource Manager"
  expect {
    number   = 45162
    category = "already_tracked"
  }
}

case "ann-text-45162" {
  text  = "Amazon FSx for Windows File Server now supports File Server Resource Manager"
  as_of = "2025-11-20T16:56:40Z"
  kind  = "announcement-text"
  expect {
    number   = 45162
    category = "already_tracked"
  }
}

case "ann-47671" {
  input = "https://aws.amazon.com/about-aws/whats-new/2026/04/aws-kms-tracks-last-usage-kms-keys/"
  as_of = "2026-04-28T17:08:25Z"
  kind  = "announcement"
  note  = "AWS KMS key last usage"
  expect {
    number   = 47671
    category = "already_tracked"
  }
}

case "ann-text-47671" {
  text  = "AWS KMS now tracks last usage of all KMS keys"
  as_of = "2026-04-28T17:08:25Z"
  kind  = "announcement-text"
  expect {
    number   = 47671
    category = "already_tracked"
  }
}

case "ann-49350" {
  input = "https://aws.amazon.com/about-aws/whats-new/2026/08/amazon-dynamodb-vector-search/"
  as_of = "2026-08-07T15:52:22Z"
  kind  = "announcement"
  note  = "Amazon DynamoDB real-time vector search"
  expect {
    number   = 49350
    category = "already_tracked"
  }
}

case "ann-text-49350" {
  text  = "Amazon DynamoDB now supports real-time vector search"
  as_of = "2026-08-07T15:52:22Z"
  kind  = "announcement-text"
  expect {
    number   = 49350
    category = "already_tracked"
  }
}

case "ann-44928" {
  input = "https://aws.amazon.com/about-aws/whats-new/2025/10/amazon-vpc-ipam-prefix-list-automation/"
  as_of = "2025-11-04T21:19:50Z"
  kind  = "announcement"
  note  = "VPC IPAM prefix list updates"
  expect {
    number   = 44928
    category = "already_tracked"
  }
}

case "ann-text-44928" {
  text  = "Today, AWS announced the ability for Amazon VPC IP Address Manager (IPAM) to automate prefix lists updates with prefix list resolver (PLR)."
  as_of = "2025-11-04T21:19:50Z"
  kind  = "announcement-text"
  expect {
    number   = 44928
    category = "already_tracked"
  }
}

# --- implemented

case "impl-45278" {
  input = "https://aws.amazon.com/about-aws/whats-new/2025/11/amazon-cloudwatch-deletion-protection-logs/"
  as_of = "2025-12-03T18:32:01Z"
  kind  = "implemented"
  note  = "CloudWatch log group deletion protection; implemented by #45298"
  expect {
    number   = 45298
    category = "already_implemented"
  }
  expect {
    number = 45278
  }
}

case "impl-45354" {
  input = "https://aws.amazon.com/about-aws/whats-new/2025/12/lambda-durable-multi-step-applications-ai-workflows/"
  as_of = "2025-12-03T17:45:26Z"
  kind  = "implemented"
  note  = "Lambda durable functions; implemented by #45359"
  expect {
    number   = 45359
    category = "already_implemented"
  }
  expect {
    number = 45354
  }
}

case "impl-47389" {
  input = "https://aws.amazon.com/about-aws/whats-new/2026/04/amazon-eks-managed-node-groups-ec2-warm-pools/"
  as_of = "2026-07-22T15:04:21Z"
  kind  = "implemented"
  note  = "EKS managed node groups support EC2 Auto Scaling warm pools; implemented by #48977"
  expect {
    number   = 48977
    category = "already_implemented"
  }
  expect {
    number = 47389
  }
}

case "impl-48487" {
  input = "https://aws.amazon.com/about-aws/whats-new/2026/05/amazon-mq-private-network-connectivity/"
  as_of = "2026-07-02T21:55:52Z"
  kind  = "implemented"
  note  = "Amazon MQ for RabbitMQ private networking; implemented by #48729"
  expect {
    number   = 48729
    category = "already_implemented"
  }
  expect {
    number = 48487
  }
}

case "impl-45014" {
  input = "https://aws.amazon.com/about-aws/whats-new/2025/11/amazon-vpc-lattice-custom-domain-name-resource-configuration/"
  as_of = "2025-11-17T20:21:19Z"
  kind  = "implemented"
  note  = "VPC Lattice custom domain names; implemented by #45085"
  expect {
    number   = 45085
    category = "already_implemented"
  }
  expect {
    number = 45014
  }
}

case "impl-45219" {
  input = "https://aws.amazon.com/about-aws/whats-new/2025/11/announcing-amazon-ecs-express-mode/"
  as_of = "2025-11-26T18:10:18Z"
  kind  = "implemented"
  note  = "ECS Express Mode; implemented by #45235"
  expect {
    number   = 45235
    category = "already_implemented"
  }
  expect {
    number = 45219
  }
}

# --- related: the tracker's "Relates" link is a similar feature, not the same one

case "rel-45362" {
  input     = "45362"
  kind      = "related"
  different = [43195]
}

case "rel-47610" {
  input     = "47610"
  kind      = "related"
  different = [40964]
}

case "rel-47542" {
  input     = "47542"
  kind      = "related"
  different = [47184]
}

case "rel-45361" {
  input     = "45361"
  kind      = "related"
  different = [45353, 45360]
}

# --- new: headline a minute before the tracker was filed

case "new-45193" {
  text      = "EC2 Auto Scaling introduces instance lifecycle policy"
  as_of     = "2025-11-21T13:50:35Z"
  kind      = "new"
  note      = "tracker #45193 filed a minute later"
  unmatched = true
}

case "new-50573" {
  text      = "AWS announces Amazon Elastic Container Service (Amazon ECS) Gateway, a new resource that simplifies ingress networking for containerized applications by dynamically provisioning and managing Application Load Balancers (ALBs) and their supporting resources directly in your account."
  as_of     = "2026-10-21T12:32:09Z"
  kind      = "new"
  note      = "tracker #50573 filed a minute later"
  unmatched = true
}

case "new-42410" {
  text      = "Today, AWS announced a new AWS Client VPN feature that monitors device networking routes, prevents VPN traffic leaks, and strengthens remote access security."
  as_of     = "2025-04-29T12:14:05Z"
  kind      = "new"
  note      = "tracker #42410 filed a minute later"
  unmatched = true
}

case "new-43082" {
  text      = "Amazon GuardDuty Extended Threat Detection now supports Amazon EKS"
  as_of     = "2025-06-18T19:06:24Z"
  kind      = "new"
  note      = "tracker #43082 filed a minute later"
  unmatched = true
}

case "new-45219" {
  text      = "Today, AWS announces Amazon Elastic Container Service (Amazon ECS) Express Mode, a new feature that empowers developers to rapidly launch containerized applications, including web applications and APIs."
  as_of     = "2025-11-22T21:39:12Z"
  kind      = "new"
  note      = "tracker #45219 filed a minute later"
  unmatched = true
}

# --- no-work: aws-sdk-go-v2 release notes (2026-11-10 and 2026-11-11) with no provider impact

case "nowork-cbor-codebuild" {
  text      = "AWS CodeBuild: This release adds Smithy RPC v2 CBOR as an additional protocol alongside the existing AWS JSON 1.1. The SDK will prioritize its most performant protocol."
  kind      = "no-work"
  unmatched = true
}

case "nowork-schema-serde-iam" {
  text      = "IAM: Enable schema-based (de)serialization for this service."
  kind      = "no-work"
  unmatched = true
}

case "nowork-retryable-conflict" {
  text      = "ARC Region switch: Adds RetryableConflictException to UpdatePlan so AWS SDKs automatically retry updates that conflict with a concurrent change."
  kind      = "no-work"
  unmatched = true
}

case "nowork-model-formatting" {
  text      = "Amazon Verified Permissions: Inconsequential changes to model formatting"
  kind      = "no-work"
  unmatched = true
}

# --- dev: queries used while building milestone 1. Reported separately because the rules were tuned on them.

case "dev-45362-code" {
  input = "45362"
  as_of = "now"
  code  = true
  kind  = "dev"
  expect {
    path     = "internal/service/fsx/s3_access_point_attachment.go"
    category = "already_implemented"
  }
  expect {
    number   = 50872
    category = "previously_considered"
  }
  same       = [50917]
  different  = [45361, 43391, 43195]
  same_paths = ["internal/service/fsx/sweep.go", "website/docs/r/fsx_s3_access_point_attachment.html.markdown"]
}

case "dev-45362-url" {
  input = "https://aws.amazon.com/about-aws/whats-new/2025/12/amazon-fsx-netapp-ontap-s3-access/"
  as_of = "now"
  kind  = "dev"
  expect {
    number   = 45362
    category = "already_tracked"
  }
  same = [50917]
}

case "dev-50921" {
  input = "50921"
  as_of = "now"
  code  = true
  kind  = "dev"
  expect {
    number   = 50924
    category = "already_tracked"
  }
}

case "dev-text-fsx" {
  text      = "FSx S3 access point support"
  kind      = "dev"
  unmatched = true
  expect {
    number   = 45362
    category = "related"
  }
}

# --- item-tracked and item-new

case "item-tracked-acm-2026-06-30" {
  item  = "aws-sdk-go-v2/acm/release-2026-06-30"
  as_of = "2026-07-01T16:43:19Z"
  kind  = "item-tracked"
  note  = "ACM release-2026-06-30: #48727 cite the release commit"
  expect {
    number   = 48727
    category = "already_tracked"
  }
}

case "item-new-acm-2026-06-30" {
  item      = "aws-sdk-go-v2/acm/release-2026-06-30"
  as_of     = "2026-07-01T16:12:19Z"
  kind      = "item-new"
  note      = "tracker #48727 filed a minute later"
  unmatched = true
}

case "item-tracked-agentregistrycontrol-2026-08-06" {
  item  = "aws-sdk-go-v2/agentregistrycontrol/release-2026-08-06"
  as_of = "2026-08-06T19:32:15Z"
  kind  = "item-tracked"
  note  = "Agent Registry Control release-2026-08-06: #48694 cite the release commit"
  expect {
    number   = 48694
    category = "already_tracked"
  }
  different = [48693]
}

case "item-tracked-bedrockagentcorecontrol-2026-08-06" {
  item  = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-08-06"
  as_of = "2026-08-07T16:05:46Z"
  kind  = "item-tracked"
  note  = "Bedrock AgentCore Control release-2026-08-06: #48694, #49352 cite the release commit"
  expect {
    number   = 48694
    category = "already_tracked"
  }
  expect {
    number   = 49352
    category = "already_tracked"
  }
  same      = [49344]
  different = [48693]
}

case "item-tracked-cloudformation-2026-06-30" {
  item  = "aws-sdk-go-v2/cloudformation/release-2026-06-30"
  as_of = "2026-07-01T16:48:40Z"
  kind  = "item-tracked"
  note  = "CloudFormation release-2026-06-30: #48728 cite the release commit"
  expect {
    number   = 48728
    category = "already_tracked"
  }
}

case "item-new-cloudformation-2026-06-30" {
  item      = "aws-sdk-go-v2/cloudformation/release-2026-06-30"
  as_of     = "2026-07-01T16:17:40Z"
  kind      = "item-new"
  note      = "tracker #48728 filed a minute later"
  unmatched = true
}

case "item-tracked-cloudwatchlogs-2026-06-22" {
  item  = "aws-sdk-go-v2/cloudwatchlogs/release-2026-06-22"
  as_of = "2026-06-24T14:03:32Z"
  kind  = "item-tracked"
  note  = "CloudWatch Logs release-2026-06-22: #48547 cite the release commit"
  expect {
    number   = 48547
    category = "already_tracked"
  }
}

case "item-new-cloudwatchlogs-2026-06-22" {
  item      = "aws-sdk-go-v2/cloudwatchlogs/release-2026-06-22"
  as_of     = "2026-06-24T13:32:32Z"
  kind      = "item-new"
  note      = "tracker #48547 filed a minute later"
  unmatched = true
}

case "item-tracked-dynamodb-2026-08-04" {
  item  = "aws-sdk-go-v2/dynamodb/release-2026-08-04"
  as_of = "2026-08-07T15:52:22Z"
  kind  = "item-tracked"
  note  = "DynamoDB release-2026-08-04: #49350 cite the release commit"
  expect {
    number   = 49350
    category = "already_tracked"
  }
}

case "item-new-dynamodb-2026-08-04" {
  item      = "aws-sdk-go-v2/dynamodb/release-2026-08-04"
  as_of     = "2026-08-07T15:21:22Z"
  kind      = "item-new"
  note      = "tracker #49350 filed a minute later"
  unmatched = true
}

case "item-tracked-ec2-2025-12-18" {
  item  = "aws-sdk-go-v2/ec2/release-2025-12-18"
  as_of = "2025-12-19T14:03:58Z"
  kind  = "item-tracked"
  note  = "EC2 release-2025-12-18: #45665 cite the release commit"
  expect {
    number   = 45665
    category = "already_tracked"
  }
}

case "item-new-ec2-2025-12-18" {
  item      = "aws-sdk-go-v2/ec2/release-2025-12-18"
  as_of     = "2025-12-19T13:32:58Z"
  kind      = "item-new"
  note      = "tracker #45665 filed a minute later"
  unmatched = true
}

case "item-tracked-ec2-2026-02-12" {
  item  = "aws-sdk-go-v2/ec2/release-2026-02-12"
  as_of = "2026-02-18T03:20:52Z"
  kind  = "item-tracked"
  note  = "EC2 release-2026-02-12: #46533 cite the release commit"
  expect {
    number   = 46533
    category = "already_tracked"
  }
  same = [46510]
}

case "item-new-ec2-2026-02-12" {
  item      = "aws-sdk-go-v2/ec2/release-2026-02-12"
  as_of     = "2026-02-17T09:16:00Z"
  kind      = "item-new"
  note      = "request #46510 filed a minute later (2026-02-17T09:17:07Z); tracker #46533 on 2026-02-18"
  unmatched = true
}

case "item-tracked-ec2-2026-04-22" {
  item  = "aws-sdk-go-v2/ec2/release-2026-04-22"
  as_of = "2026-04-23T18:29:47Z"
  kind  = "item-tracked"
  note  = "EC2 release-2026-04-22: #47609 cite the release commit"
  expect {
    number   = 47609
    category = "already_tracked"
  }
}

case "item-new-ec2-2026-04-22" {
  item      = "aws-sdk-go-v2/ec2/release-2026-04-22"
  as_of     = "2026-04-23T17:58:47Z"
  kind      = "item-new"
  note      = "tracker #47609 filed a minute later"
  unmatched = true
}

case "item-tracked-ecs-2026-04-01" {
  item  = "aws-sdk-go-v2/ecs/release-2026-04-01"
  as_of = "2026-04-02T12:36:04Z"
  kind  = "item-tracked"
  note  = "ECS release-2026-04-01: #47200 cite the release commit"
  expect {
    number   = 47200
    category = "already_tracked"
  }
}

case "item-new-ecs-2026-04-01" {
  item      = "aws-sdk-go-v2/ecs/release-2026-04-01"
  as_of     = "2026-04-02T12:05:04Z"
  kind      = "item-new"
  note      = "tracker #47200 filed a minute later"
  unmatched = true
}

case "item-tracked-eks-2025-12-01" {
  item  = "aws-sdk-go-v2/eks/release-2025-12-01"
  as_of = "2025-12-01T07:21:34Z"
  kind  = "item-tracked"
  note  = "EKS release-2025-12-01: #45324 cite the release commit"
  expect {
    number   = 45324
    category = "already_tracked"
  }
  same = [45326]
}

case "item-new-eks-2025-12-01" {
  item      = "aws-sdk-go-v2/eks/release-2025-12-01"
  as_of     = "2025-12-01T06:50:34Z"
  kind      = "item-new"
  note      = "tracker #45324 filed a minute later"
  unmatched = true
}

case "item-tracked-eks-2026-04-07" {
  item  = "aws-sdk-go-v2/eks/release-2026-04-07"
  as_of = "2026-04-09T21:15:30Z"
  kind  = "item-tracked"
  note  = "EKS release-2026-04-07: #47389 cite the release commit"
  expect {
    number   = 47389
    category = "already_tracked"
  }
}

case "item-new-eks-2026-04-07" {
  item      = "aws-sdk-go-v2/eks/release-2026-04-07"
  as_of     = "2026-04-09T20:44:30Z"
  kind      = "item-new"
  note      = "tracker #47389 filed a minute later"
  unmatched = true
}

case "item-tracked-eks-2026-06-18" {
  item  = "aws-sdk-go-v2/eks/release-2026-06-18"
  as_of = "2026-06-20T12:35:01Z"
  kind  = "item-tracked"
  note  = "EKS release-2026-06-18: #48470, #48497 cite the release commit"
  expect {
    number   = 48470
    category = "already_tracked"
  }
  expect {
    number   = 48497
    category = "already_tracked"
  }
}

case "item-new-eks-2026-06-18" {
  item      = "aws-sdk-go-v2/eks/release-2026-06-18"
  as_of     = "2026-06-19T00:00:07Z"
  kind      = "item-new"
  note      = "tracker #48470 filed a minute later"
  unmatched = true
}

case "item-tracked-eks-2026-06-30" {
  item  = "aws-sdk-go-v2/eks/release-2026-06-30"
  as_of = "2026-07-02T14:17:44Z"
  kind  = "item-tracked"
  note  = "EKS release-2026-06-30: #48751 cite the release commit"
  expect {
    number   = 48751
    category = "already_tracked"
  }
}

case "item-new-eks-2026-06-30" {
  item      = "aws-sdk-go-v2/eks/release-2026-06-30"
  as_of     = "2026-07-02T13:46:44Z"
  kind      = "item-new"
  note      = "tracker #48751 filed a minute later"
  unmatched = true
}

case "item-tracked-fsx-2025-12-02" {
  item  = "aws-sdk-go-v2/fsx/release-2025-12-02"
  as_of = "2025-12-02T20:13:26Z"
  kind  = "item-tracked"
  note  = "FSx release-2025-12-02: #45362 cite the release commit"
  expect {
    number   = 45362
    category = "already_tracked"
  }
}

case "item-new-fsx-2025-12-02" {
  item      = "aws-sdk-go-v2/fsx/release-2025-12-02"
  as_of     = "2025-12-02T19:42:26Z"
  kind      = "item-new"
  note      = "tracker #45362 filed a minute later"
  unmatched = true
}

case "item-tracked-grafana-2026-02-17" {
  item  = "aws-sdk-go-v2/grafana/release-2026-02-17"
  as_of = "2026-02-19T14:07:45Z"
  kind  = "item-tracked"
  note  = "grafana release-2026-02-17: #46559 cite the release commit"
  expect {
    number   = 46559
    category = "already_tracked"
  }
}

case "item-new-grafana-2026-02-17" {
  item      = "aws-sdk-go-v2/grafana/release-2026-02-17"
  as_of     = "2026-02-19T13:36:45Z"
  kind      = "item-new"
  note      = "tracker #46559 filed a minute later"
  unmatched = true
}

case "item-tracked-kinesis-2026-08-31" {
  item  = "aws-sdk-go-v2/kinesis/release-2026-08-31"
  as_of = "2026-09-02T13:36:11Z"
  kind  = "item-tracked"
  note  = "Kinesis release-2026-08-31: #49792 cite the release commit"
  expect {
    number   = 49792
    category = "already_tracked"
  }
}

case "item-new-kinesis-2026-08-31" {
  item      = "aws-sdk-go-v2/kinesis/release-2026-08-31"
  as_of     = "2026-09-02T13:05:11Z"
  kind      = "item-new"
  note      = "tracker #49792 filed a minute later"
  unmatched = true
}

case "item-tracked-kms-2026-04-27" {
  item  = "aws-sdk-go-v2/kms/release-2026-04-27"
  as_of = "2026-04-28T17:08:25Z"
  kind  = "item-tracked"
  note  = "KMS release-2026-04-27: #47671 cite the release commit"
  expect {
    number   = 47671
    category = "already_tracked"
  }
}

case "item-new-kms-2026-04-27" {
  item      = "aws-sdk-go-v2/kms/release-2026-04-27"
  as_of     = "2026-04-28T16:37:25Z"
  kind      = "item-new"
  note      = "tracker #47671 filed a minute later"
  unmatched = true
}

case "item-tracked-lambda-2025-12-01" {
  item  = "aws-sdk-go-v2/lambda/release-2025-12-01"
  as_of = "2025-12-01T13:34:01Z"
  kind  = "item-tracked"
  note  = "Lambda release-2025-12-01: #45332 cite the release commit"
  expect {
    number   = 45332
    category = "already_tracked"
  }
}

case "item-new-lambda-2025-12-01" {
  item      = "aws-sdk-go-v2/lambda/release-2025-12-01"
  as_of     = "2025-12-01T13:03:01Z"
  kind      = "item-new"
  note      = "tracker #45332 filed a minute later"
  unmatched = true
}

case "item-tracked-lambda-2025-12-02" {
  item  = "aws-sdk-go-v2/lambda/release-2025-12-02"
  as_of = "2025-12-02T17:04:38Z"
  kind  = "item-tracked"
  note  = "Lambda release-2025-12-02: #45354 cite the release commit"
  expect {
    number   = 45354
    category = "already_tracked"
  }
}

case "item-tracked-lambdacore-2026-06-22" {
  item  = "aws-sdk-go-v2/lambdacore/release-2026-06-22"
  as_of = "2026-06-23T13:58:51Z"
  kind  = "item-tracked"
  note  = "Lambda Core release-2026-06-22: #48526 cite the release commit"
  expect {
    number   = 48526
    category = "already_tracked"
  }
}

case "item-new-lambdacore-2026-06-22" {
  item      = "aws-sdk-go-v2/lambdacore/release-2026-06-22"
  as_of     = "2026-06-23T13:27:51Z"
  kind      = "item-new"
  note      = "tracker #48526 filed a minute later"
  unmatched = true
}

case "item-tracked-lambdamicrovms-2026-06-22" {
  item  = "aws-sdk-go-v2/lambdamicrovms/release-2026-06-22"
  as_of = "2026-06-23T13:58:51Z"
  kind  = "item-tracked"
  note  = "Lambda Microvms release-2026-06-22: #48526 cite the release commit"
  expect {
    number   = 48526
    category = "already_tracked"
  }
}

case "item-new-lambdamicrovms-2026-06-22" {
  item      = "aws-sdk-go-v2/lambdamicrovms/release-2026-06-22"
  as_of     = "2026-06-23T13:27:51Z"
  kind      = "item-new"
  note      = "tracker #48526 filed a minute later"
  unmatched = true
}

case "item-tracked-lambdaweb-2026-10-12" {
  item  = "aws-sdk-go-v2/lambdaweb/release-2026-10-12"
  as_of = "2026-10-13T01:48:51Z"
  kind  = "item-tracked"
  note  = "Lambda Web release-2026-10-12: #50429 cite the release commit"
  expect {
    number   = 50429
    category = "already_tracked"
  }
  same = [50341]
}

case "item-new-lambdaweb-2026-10-12" {
  item      = "aws-sdk-go-v2/lambdaweb/release-2026-10-12"
  as_of     = "2026-10-13T01:17:51Z"
  kind      = "item-new"
  note      = "tracker #50429 filed a minute later"
  unmatched = true
}

case "item-tracked-mq-2026-06-17" {
  item  = "aws-sdk-go-v2/mq/release-2026-06-17"
  as_of = "2026-06-19T14:09:53Z"
  kind  = "item-tracked"
  note  = "mq release-2026-06-17: #48487 cite the release commit"
  expect {
    number   = 48487
    category = "already_tracked"
  }
}

case "item-new-mq-2026-06-17" {
  item      = "aws-sdk-go-v2/mq/release-2026-06-17"
  as_of     = "2026-06-19T13:38:53Z"
  kind      = "item-new"
  note      = "tracker #48487 filed a minute later"
  unmatched = true
}

case "item-tracked-mq-2026-07-14" {
  item  = "aws-sdk-go-v2/mq/release-2026-07-14"
  as_of = "2026-07-17T19:06:10Z"
  kind  = "item-tracked"
  note  = "mq release-2026-07-14: #49008 cite the release commit"
  expect {
    number   = 49008
    category = "already_tracked"
  }
  same = [49010]
}

case "item-new-mq-2026-07-14" {
  item      = "aws-sdk-go-v2/mq/release-2026-07-14"
  as_of     = "2026-07-17T18:35:10Z"
  kind      = "item-new"
  note      = "tracker #49008 filed a minute later"
  unmatched = true
}

case "item-tracked-networkmanager-2026-10-22" {
  item  = "aws-sdk-go-v2/networkmanager/release-2026-10-22"
  as_of = "2026-10-23T18:05:51Z"
  kind  = "item-tracked"
  note  = "NetworkManager release-2026-10-22: #50613 cite the release commit"
  expect {
    number   = 50613
    category = "already_tracked"
  }
}

case "item-new-networkmanager-2026-10-22" {
  item      = "aws-sdk-go-v2/networkmanager/release-2026-10-22"
  as_of     = "2026-10-23T17:34:51Z"
  kind      = "item-new"
  note      = "tracker #50613 filed a minute later"
  unmatched = true
}

case "item-tracked-odb-2026-08-12" {
  item  = "aws-sdk-go-v2/odb/release-2026-08-12"
  as_of = "2026-08-13T14:02:35Z"
  kind  = "item-tracked"
  note  = "odb release-2026-08-12: #49464 cite the release commit"
  expect {
    number   = 49464
    category = "already_tracked"
  }
}

case "item-new-odb-2026-08-12" {
  item      = "aws-sdk-go-v2/odb/release-2026-08-12"
  as_of     = "2026-08-13T13:31:35Z"
  kind      = "item-new"
  note      = "tracker #49464 filed a minute later"
  unmatched = true
}

case "item-tracked-opensearch-2026-07-01" {
  item  = "aws-sdk-go-v2/opensearch/release-2026-07-01"
  as_of = "2026-07-02T14:12:32Z"
  kind  = "item-tracked"
  note  = "OpenSearch release-2026-07-01: #48750 cite the release commit"
  expect {
    number   = 48750
    category = "already_tracked"
  }
}

case "item-new-opensearch-2026-07-01" {
  item      = "aws-sdk-go-v2/opensearch/release-2026-07-01"
  as_of     = "2026-07-02T13:41:32Z"
  kind      = "item-new"
  note      = "tracker #48750 filed a minute later"
  unmatched = true
}

case "item-tracked-rds-2026-03-24" {
  item  = "aws-sdk-go-v2/rds/release-2026-03-24"
  as_of = "2026-03-26T12:40:08Z"
  kind  = "item-tracked"
  note  = "RDS release-2026-03-24: #47117 cite the release commit"
  expect {
    number   = 47117
    category = "already_tracked"
  }
}

case "item-new-rds-2026-03-24" {
  item      = "aws-sdk-go-v2/rds/release-2026-03-24"
  as_of     = "2026-03-26T12:09:08Z"
  kind      = "item-new"
  note      = "tracker #47117 filed a minute later"
  unmatched = true
}

case "item-tracked-resiliencehubv2-2026-05-28" {
  item  = "aws-sdk-go-v2/resiliencehubv2/release-2026-05-28"
  as_of = "2026-05-29T14:37:02Z"
  kind  = "item-tracked"
  note  = "resiliencehubv2 release-2026-05-28: #48122 cite the release commit"
  expect {
    number   = 48122
    category = "already_tracked"
  }
}

case "item-new-resiliencehubv2-2026-05-28" {
  item      = "aws-sdk-go-v2/resiliencehubv2/release-2026-05-28"
  as_of     = "2026-05-29T14:06:02Z"
  kind      = "item-new"
  note      = "tracker #48122 filed a minute later"
  unmatched = true
}

case "item-tracked-s3-2026-03-12" {
  item  = "aws-sdk-go-v2/s3/release-2026-03-12"
  as_of = "2026-03-12T20:26:12Z"
  kind  = "item-tracked"
  note  = "S3 release-2026-03-12: #46902 cite the release commit"
  expect {
    number   = 46902
    category = "already_tracked"
  }
}

case "item-new-s3-2026-03-12" {
  item      = "aws-sdk-go-v2/s3/release-2026-03-12"
  as_of     = "2026-03-12T19:55:12Z"
  kind      = "item-new"
  note      = "tracker #46902 filed a minute later"
  unmatched = true
}

case "item-tracked-s3-2026-04-22" {
  item  = "aws-sdk-go-v2/s3/release-2026-04-22"
  as_of = "2026-04-23T18:36:08Z"
  kind  = "item-tracked"
  note  = "S3 release-2026-04-22: #47610 cite the release commit"
  expect {
    number   = 47610
    category = "already_tracked"
  }
}

case "item-new-s3-2026-04-22" {
  item      = "aws-sdk-go-v2/s3/release-2026-04-22"
  as_of     = "2026-04-23T18:05:08Z"
  kind      = "item-new"
  note      = "tracker #47610 filed a minute later"
  unmatched = true
}

case "item-tracked-s3-2026-06-16" {
  item  = "aws-sdk-go-v2/s3/release-2026-06-16"
  as_of = "2026-06-17T17:06:21Z"
  kind  = "item-tracked"
  note  = "S3 release-2026-06-16: #48444 cite the release commit"
  expect {
    number   = 48444
    category = "already_tracked"
  }
}

case "item-new-s3-2026-06-16" {
  item      = "aws-sdk-go-v2/s3/release-2026-06-16"
  as_of     = "2026-06-17T16:35:21Z"
  kind      = "item-new"
  note      = "tracker #48444 filed a minute later"
  unmatched = true
}

case "item-tracked-s3-2026-08-06" {
  item  = "aws-sdk-go-v2/s3/release-2026-08-06"
  as_of = "2026-08-07T15:58:51Z"
  kind  = "item-tracked"
  note  = "S3 release-2026-08-06: #49351 cite the release commit"
  expect {
    number   = 49351
    category = "already_tracked"
  }
}

case "item-new-s3-2026-08-06" {
  item      = "aws-sdk-go-v2/s3/release-2026-08-06"
  as_of     = "2026-08-07T15:27:51Z"
  kind      = "item-new"
  note      = "tracker #49351 filed a minute later"
  unmatched = true
}

case "item-tracked-s3-2026-09-08" {
  item  = "aws-sdk-go-v2/s3/release-2026-09-08"
  as_of = "2026-09-09T12:27:55Z"
  kind  = "item-tracked"
  note  = "S3 release-2026-09-08: #49909 cite the release commit"
  expect {
    number   = 49909
    category = "already_tracked"
  }
}

case "item-new-s3-2026-09-08" {
  item      = "aws-sdk-go-v2/s3/release-2026-09-08"
  as_of     = "2026-09-09T11:56:55Z"
  kind      = "item-new"
  note      = "tracker #49909 filed a minute later"
  unmatched = true
}

case "item-tracked-s3control-2025-12-02" {
  item  = "aws-sdk-go-v2/s3control/release-2025-12-02"
  as_of = "2025-12-02T20:13:26Z"
  kind  = "item-tracked"
  note  = "S3 Control release-2025-12-02: #45362 cite the release commit"
  expect {
    number   = 45362
    category = "already_tracked"
  }
}

case "item-new-s3control-2025-12-02" {
  item      = "aws-sdk-go-v2/s3control/release-2025-12-02"
  as_of     = "2025-12-02T19:42:26Z"
  kind      = "item-new"
  note      = "tracker #45362 filed a minute later"
  unmatched = true
}

case "item-tracked-s3control-2026-09-08" {
  item  = "aws-sdk-go-v2/s3control/release-2026-09-08"
  as_of = "2026-09-09T12:27:55Z"
  kind  = "item-tracked"
  note  = "S3 Control release-2026-09-08: #49909 cite the release commit"
  expect {
    number   = 49909
    category = "already_tracked"
  }
}

case "item-new-s3control-2026-09-08" {
  item      = "aws-sdk-go-v2/s3control/release-2026-09-08"
  as_of     = "2026-09-09T11:56:55Z"
  kind      = "item-new"
  note      = "tracker #49909 filed a minute later"
  unmatched = true
}

case "item-tracked-s3tables-2025-12-02" {
  item  = "aws-sdk-go-v2/s3tables/release-2025-12-02"
  as_of = "2025-12-02T19:49:01Z"
  kind  = "item-tracked"
  note  = "S3Tables release-2025-12-02: #45353, #45361 cite the release commit"
  expect {
    number   = 45353
    category = "already_tracked"
  }
  expect {
    number   = 45361
    category = "already_tracked"
  }
  same = [45360]
}

# --- item-no-work

case "item-nowork-ec2-2026-09-04" {
  item      = "aws-sdk-go-v2/ec2/release-2026-09-04"
  as_of     = "2026-09-10"
  kind      = "item-no-work"
  note      = "ValidateSecurityGroupQuotasForInterface is for AWS services only; the bump PR #49854 cites the release commit and has the ec2 label"
  unmatched = true
  different = [49854]
}

# --- gap sample: item-gap, item-covered, and item-no-work

case "item-nowork-mediaconvert-2026-07-01" {
  item  = "aws-sdk-go-v2/mediaconvert/release-2026-07-01"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "job template and preset settings; the provider has no job template or preset resource (#47145 tracks one)"
  unmatched = true
}

case "item-nowork-gamelift-2026-06-18" {
  item  = "aws-sdk-go-v2/gamelift/release-2026-06-18"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "container group definitions, which the provider does not implement"
  unmatched = true
}

case "item-nowork-connect-2026-01-27" {
  item  = "aws-sdk-go-v2/connect/release-2026-01-27"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "StartTaskContact starts a contact, not a resource"
  unmatched = true
}

case "item-nowork-cleanrooms-2026-07-27" {
  item  = "aws-sdk-go-v2/cleanrooms/release-2026-07-27"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "worker type for protected queries, which are not resources"
  unmatched = true
}

case "item-nowork-sagemaker-2026-03-11" {
  item  = "aws-sdk-go-v2/sagemaker/release-2026-03-11"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "training plan extensions; the provider has no training plan resource"
  unmatched = true
}

case "item-nowork-bcmdataexports-2026-07-27" {
  item  = "aws-sdk-go-v2/bcmdataexports/release-2026-07-27"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "new enum values; aws_bcmdataexports_export validates against the SDK enum, so the bump covers it"
  unmatched = true
}

case "item-nowork-glue-2026-10-12" {
  item  = "aws-sdk-go-v2/glue/release-2026-10-12"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "data quality result V2 reads and publishes; no resource to manage"
  unmatched = true
}

case "item-nowork-cloudformation-2026-07-31-2" {
  item  = "aws-sdk-go-v2/cloudformation/release-2026-07-31.2"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "an output-only DescribeChangeSet enum value"
  unmatched = true
}

case "item-nowork-sagemaker-2026-04-10" {
  item  = "aws-sdk-go-v2/sagemaker/release-2026-04-10"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "StartClusterHealthCheck and HyperPod node additions, not resource configuration"
  unmatched = true
}

case "item-nowork-connect-2025-12-29" {
  item  = "aws-sdk-go-v2/connect/release-2025-12-29"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "DescribeContact output; contacts are not resources"
  unmatched = true
}

case "item-nowork-codecommit-2026-08-13" {
  item  = "aws-sdk-go-v2/codecommit/release-2026-08-13"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "GetBlobDifferences compares commits; not a resource or a useful data source"
  unmatched = true
}

case "item-nowork-glue-2026-05-14" {
  item  = "aws-sdk-go-v2/glue/release-2026-05-14"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "a GetCatalogs filter"
  unmatched = true
}

case "item-nowork-datazone-2026-09-30" {
  item  = "aws-sdk-go-v2/datazone/release-2026-09-30"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "notebook runs, which are not resources"
  unmatched = true
}

case "item-nowork-sagemaker-2026-08-07" {
  item  = "aws-sdk-go-v2/sagemaker/release-2026-08-07"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "new notebook instance statuses; the waiter targets InService and Stopped"
  unmatched = true
}

case "item-nowork-bedrock-2026-05-14" {
  item  = "aws-sdk-go-v2/bedrock/release-2026-05-14"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "advanced prompt optimization jobs, which run once"
  unmatched = true
}

case "item-nowork-bedrock-2026-05-28" {
  item  = "aws-sdk-go-v2/bedrock/release-2026-05-28"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "CreateCustomModel, which the provider does not call"
  unmatched = true
}

case "item-nowork-sagemaker-2026-05-19" {
  item  = "aws-sdk-go-v2/sagemaker/release-2026-05-19"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "new instance types; aws_sagemaker_notebook_instance does not validate instance_type"
  unmatched = true
}

case "item-nowork-ec2-2026-06-02" {
  item  = "aws-sdk-go-v2/ec2/release-2026-06-02"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-no-work"
  note  = "capacity reservation cancellation quotes, which are transient"
  unmatched = true
}

case "item-gap-fsx-2026-11-20" {
  item  = "aws-sdk-go-v2/fsx/release-2026-11-20"
  as_of = "2026-11-24T00:00:00Z"
  code  = true
  kind  = "item-gap"
  note  = "ONTAP third generation: deployment_type validates with the SDK type at v1.74.6, and throughput limits stop at 6144 (#51586, #51398)"
  state = "gap"
  unmatched = true
}

case "item-gap-docdb-2026-09-21" {
  item  = "aws-sdk-go-v2/docdb/release-2026-09-21"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-gap"
  note  = "aws_docdb_cluster has no copy_tags_to_snapshot"
  unmatched = true
}

case "item-gap-batch-2026-09-30" {
  item  = "aws-sdk-go-v2/batch/release-2026-09-30"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-gap"
  note  = "aws_batch_compute_environment eks_configuration has no access entry"
  unmatched = true
}

case "item-gap-medialive-2026-06-10" {
  item  = "aws-sdk-go-v2/medialive/release-2026-06-10"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-gap"
  note  = "aws_medialive_channel has no premix or peak limiter settings"
  unmatched = true
}

case "item-gap-configservice-2026-07-02" {
  item  = "aws-sdk-go-v2/configservice/release-2026-07-02"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-gap"
  note  = "the organization rule and conformance pack resources have no tags"
  unmatched = true
}

case "item-gap-quicksight-2026-05-29" {
  item  = "aws-sdk-go-v2/quicksight/release-2026-05-29"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-gap"
  note  = "no OAuth client application resource"
  unmatched = true
}

case "item-gap-kafkaconnect-2026-10-22" {
  item  = "aws-sdk-go-v2/kafkaconnect/release-2026-10-22"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-gap"
  note  = "aws_mskconnect_connector cannot pause or resume, and has no skip_health_validation"
  unmatched = true
  different = [50823]
}

case "item-gap-rds-2026-08-27" {
  item  = "aws-sdk-go-v2/rds/release-2026-08-27"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-gap"
  note  = "aws_db_snapshot has no full snapshot size attribute"
  unmatched = true
}

case "item-gap-appstream-2026-06-19" {
  item  = "aws-sdk-go-v2/appstream/release-2026-06-19"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-gap"
  note  = "aws_appstream_stack has no agent access configuration at all"
  unmatched = true
}

case "item-covered-arcregionswitch-2026-02-27" {
  item  = "aws-sdk-go-v2/arcregionswitch/release-2026-02-27"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-covered"
  note  = "RDS read replica execution blocks were added to plan.go on 2026-03-16 (PR #49675)"
  expect {
    path     = "internal/service/arcregionswitch/plan.go"
    category = "already_implemented"
  }
  same = [46965]
}

case "item-covered-bedrockagent-2026-08-28-2" {
  item  = "aws-sdk-go-v2/bedrockagent/release-2026-08-28.2"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-covered"
  note  = "sync_schedule was added to aws_bedrockagent_data_source in 791712d0633 (2026-10-09)"
  expect {
    path     = "internal/service/bedrockagent/data_source.go"
    category = "already_implemented"
  }
  same = [49958, 49888]
}

case "item-covered-cloudwatch-2026-05-01" {
  item  = "aws-sdk-go-v2/cloudwatch/release-2026-05-01"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-covered"
  note  = "#48548 r/aws_cloudwatch_dashboard: Tagging support"
  expect {
    number   = 48548
    category = "already_tracked"
  }
}

case "item-covered-networkfirewall-2026-10-21" {
  item  = "aws-sdk-go-v2/networkfirewall/release-2026-10-21"
  as_of = "2026-11-16T12:00:00Z"
  code  = true
  kind  = "item-covered"
  note  = "#50592 merged route53_resolved_ip_validation; names the member, not an operation (#23)"
  expect {
    number   = 50592
    category = "already_implemented"
  }
  same = [50582, 50589]
  different = [50901]
}

case "item-covered-cloudwatch-2026-10-19" {
  item  = "aws-sdk-go-v2/cloudwatch/release-2026-10-19"
  as_of = "2026-11-16T12:00:00Z"
  code  = true
  kind  = "item-covered"
  note  = "#50590 and PR #50742 name ActionConfiguration / action_configuration (#23)"
  expect {
    number   = 50590
    category = "already_tracked"
  }
  expect {
    number   = 50742
    category = "already_tracked"
  }
}

case "item-covered-dynamodb-2026-10-20" {
  item  = "aws-sdk-go-v2/dynamodb/release-2026-10-20"
  as_of = "2026-11-16T12:00:00Z"
  code  = true
  kind  = "item-covered"
  note  = "#50616 links the matched announcement and names disassociation_protection_enabled (#23)"
  expect {
    number   = 50616
    category = "already_tracked"
  }
  same = [50619, 50656]
  different = [50777]
}

case "item-covered-ec2-2026-10-22" {
  item  = "aws-sdk-go-v2/ec2/release-2026-10-22"
  as_of = "2026-11-17T12:00:00Z"
  code  = true
  kind  = "item-covered"
  note  = "tracker #50613 and its PRs carry service/transitgateway, an ec2 sub-service (#22); the Cloud WAN PRs are the networkmanager item's work"
  expect {
    number   = 50613
    category = "already_tracked"
  }
  same = [50669, 50672, 50683]
  different = [50689, 50690, 50700]
}

case "item-covered-cognitoidentityprovider-2026-06-01" {
  item  = "aws-sdk-go-v2/cognitoidentityprovider/release-2026-06-01"
  as_of = "2026-11-12T21:00:00Z"
  code  = true
  kind  = "item-covered"
  note  = "open PR #48670 adds aws_cognito_user_pool_replica"
  expect {
    number   = 48670
    category = "already_tracked"
  }
  same = [48227]
}

# --- covered sample: item-covered-sample and item-partial

case "item-covered-sample-accountaccess-2026-08-11" {
  item  = "aws-sdk-go-v2/accountaccess/release-2026-08-11"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [49553]
  same_paths = [
    "internal/service/accountaccess/application.go",
    "internal/service/accountaccess/application_data_source.go",
    "internal/service/accountaccess/entitlement.go",
    "internal/service/accountaccess/sweep.go",
  ]
}

case "item-covered-sample-athena-2026-11-06" {
  item  = "aws-sdk-go-v2/athena/release-2026-11-06"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "covered by #50887 and #50893; SystemTableStatuses is documented as read-only and ignored on write, so it isn't an argument (#25; relabeled from partial after seeing output)"
  state = "covered"
  same  = [50887, 50893]
}

case "item-covered-sample-bedrockagentcorecontrol-2026-02-05" {
  item  = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-02-05"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same_paths = [
    "internal/service/bedrockagentcore/browser_profile.go",
  ]
}

case "item-covered-sample-bedrockagentcorecontrol-2026-04-22" {
  item  = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-04-22"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  different = [48496, 48654, 49749, 50088, 50654, 50663]
  same_paths = [
    "internal/service/bedrockagentcore/harness.go",
  ]
}

case "item-covered-sample-bedrockagentcorecontrol-2026-09-03" {
  item  = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-09-03"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "online evaluation config log group prefixes, metrics namespace, and result destination have no code or issue"
  state = "partial"
  same  = [49882, 49947]
}

case "item-covered-sample-bedrockdataautomation-2026-04-02" {
  item  = "aws-sdk-go-v2/bedrockdataautomation/release-2026-04-02"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [50727]
  same_paths = [
    "internal/service/bedrockdataautomation/library.go",
  ]
}

case "item-covered-sample-cloudwatch-2026-02-24" {
  item  = "aws-sdk-go-v2/cloudwatch/release-2026-02-24"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [46750]
  same_paths = [
    "internal/service/cloudwatch/alarm_mute_rule.go",
  ]
}

case "item-covered-sample-cloudwatch-2026-04-02" {
  item  = "aws-sdk-go-v2/cloudwatch/release-2026-04-02"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [50390, 47446, 47449]
  same_paths = [
    "internal/service/cloudwatch/otel_enrichment.go",
  ]
}

case "item-covered-sample-cloudwatchlogs-2025-12-02" {
  item  = "aws-sdk-go-v2/cloudwatchlogs/release-2025-12-02"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [48137, 48190]
  different = [48286]
  same_paths = [
    "internal/service/logs/s3_table_integration_source.go",
  ]
}

case "item-covered-sample-cloudwatchomni-2026-09-22" {
  item  = "aws-sdk-go-v2/cloudwatchomni/release-2026-09-22"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work, except the GetSpaceCredentialsForOrganization ephemeral resource (#86): no code, and #50218 doesn't name it; relabeled 2026-11-24"
  state = "partial"
  same  = [50329, 50385, 50428, 50471, 50482, 50483, 50551, 50660, 50679, 50218]
  same_paths = [
    "internal/service/cloudwatchomni/access_grant.go",
    "internal/service/cloudwatchomni/access_grant_list.go",
    "internal/service/cloudwatchomni/access_profile.go",
    "internal/service/cloudwatchomni/dashboard.go",
    "internal/service/cloudwatchomni/domain.go",
    "internal/service/cloudwatchomni/domain_list.go",
    "internal/service/cloudwatchomni/organization_domain.go",
    "internal/service/cloudwatchomni/organization_domain_list.go",
    "internal/service/cloudwatchomni/space.go",
    "internal/service/cloudwatchomni/view.go",
  ]
}

case "item-covered-sample-devopsagent-2026-03-30" {
  item  = "aws-sdk-go-v2/devopsagent/release-2026-03-30"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "private connection (open PR #48148, not cited) and operator app have no code; first labeled covered"
  state = "partial"
  same  = [47795, 50711, 50712]
  same_paths = [
    "internal/service/devopsagent/agent_space.go",
  ]
}

case "item-covered-sample-devopsagent-2026-06-08" {
  item  = "aws-sdk-go-v2/devopsagent/release-2026-06-08"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same_paths = [
    "internal/service/devopsagent/asset.go",
    "internal/service/devopsagent/asset_file.go",
    "internal/service/devopsagent/asset_file_list.go",
  ]
}

case "item-covered-sample-ec2-2026-02-10" {
  item  = "aws-sdk-go-v2/ec2/release-2026-02-10"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "aws_instance secondary_interfaces has no code or issue; the launch template has it"
  state = "partial"
  different = [46552]
  same_paths = [
    "internal/service/ec2/ec2_secondary_network.go",
    "internal/service/ec2/ec2_secondary_subnet.go",
  ]
}

case "item-covered-sample-ec2-2026-07-29" {
  item  = "aws-sdk-go-v2/ec2/release-2026-07-29"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same_paths = [
    "internal/service/ec2/transitgateway_policy_table_entry.go",
  ]
}

case "item-covered-sample-ecs-2026-10-20" {
  item  = "aws-sdk-go-v2/ecs/release-2026-10-20"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [50894, 50895, 50573, 50677, 50896]
}

case "item-covered-sample-kafka-2026-02-10-2" {
  item  = "aws-sdk-go-v2/kafka/release-2026-02-10.2"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [46640]
  different = [50323, 50388, 50721, 50723]
  same_paths = [
    "internal/service/kafka/topic.go",
  ]
}

case "item-covered-sample-kafka-2026-07-30" {
  item  = "aws-sdk-go-v2/kafka/release-2026-07-30"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [49266]
  same_paths = [
    "internal/service/kafka/channel.go",
  ]
}

case "item-covered-sample-lambda-2026-08-20" {
  item  = "aws-sdk-go-v2/lambda/release-2026-08-20"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [49866]
  same_paths = [
    "internal/service/lambda/resource_policy.go",
  ]
}

case "item-covered-sample-lambdaweb-2026-10-01" {
  item  = "aws-sdk-go-v2/lambdaweb/release-2026-10-01"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [50341, 50452]
  different = [50719]
  same_paths = [
    "internal/service/lambdaweb/function.go",
    "internal/service/lambdaweb/function_endpoint.go",
    "internal/service/lambdaweb/function_revision.go",
    "internal/service/lambdaweb/generate.go",
    "internal/service/lambdaweb/resource_policy.go",
    "internal/service/lambdaweb/tags_gen.go",
  ]
}

case "item-covered-sample-networkfirewall-2026-11-10" {
  item  = "aws-sdk-go-v2/networkfirewall/release-2026-11-10"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "rule group firewall_rule_group and ips_rule_group have no code; the policy v2 tracker #50901 does not mention them; first labeled covered"
  state = "partial"
  same  = [50901]
}

case "item-covered-sample-observabilityadmin-2025-12-02" {
  item  = "aws-sdk-go-v2/observabilityadmin/release-2025-12-02"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [48137, 48190]
  different = [48286]
  same_paths = [
    "internal/service/observabilityadmin/s3_table_integration.go",
    "internal/service/observabilityadmin/telemetry_pipeline.go",
  ]
}

case "item-covered-sample-observabilityadmin-2026-09-22" {
  item  = "aws-sdk-go-v2/observabilityadmin/release-2026-09-22"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "centralization rule context graph configuration has no code or issue"
  state = "partial"
  same  = [50505, 50529]
  same_paths = [
    "internal/service/observabilityadmin/dataset_integration.go",
  ]
}

case "item-covered-sample-odb-2026-06-09" {
  item  = "aws-sdk-go-v2/odb/release-2026-06-09"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "autonomous database backup has no code or issue"
  state = "partial"
  same  = [48991]
  same_paths = [
    "internal/service/odb/autonomous_database.go",
  ]
}

case "item-covered-sample-opensearch-2026-03-31" {
  item  = "aws-sdk-go-v2/opensearch/release-2026-03-31"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [49494, 50606]
}

case "item-covered-sample-pricingplanmanager-2026-07-30" {
  item  = "aws-sdk-go-v2/pricingplanmanager/release-2026-07-30"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [45450, 49235]
  different = [50498]
  same_paths = [
    "internal/service/pricingplanmanager/subscription.go",
  ]
}

case "item-covered-sample-s3-2026-01-28" {
  item  = "aws-sdk-go-v2/s3/release-2026-01-28"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [46261, 46264, 46286]
}

case "item-covered-sample-s3files-2026-04-07" {
  item  = "aws-sdk-go-v2/s3files/release-2026-04-07"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [47333, 47334, 47336, 47337]
  different = [47430, 47510, 47575, 47588, 47664, 47753, 47760, 48725, 49204, 50920]
  same_paths = [
    "internal/service/s3files/access_point.go",
    "internal/service/s3files/file_system.go",
    "internal/service/s3files/file_system_list.go",
    "internal/service/s3files/file_system_policy.go",
    "internal/service/s3files/file_systems_data_source.go",
    "internal/service/s3files/mount_target.go",
    "internal/service/s3files/sweep.go",
    "internal/service/s3files/synchronization_configuration.go",
  ]
}

case "item-covered-sample-sagemaker-2025-12-02" {
  item  = "aws-sdk-go-v2/sagemaker/release-2025-12-02"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same_paths = [
    "internal/service/sagemaker/mlflow_app.go",
  ]
}

case "item-covered-sample-ssoadmin-2026-02-03" {
  item  = "aws-sdk-go-v2/ssoadmin/release-2026-02-03"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same  = [48126, 48397, 48398]
  same_paths = [
    "internal/service/ssoadmin/region.go",
  ]
}

case "item-covered-sample-uxc-2026-03-25" {
  item  = "aws-sdk-go-v2/uxc/release-2026-03-25"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-covered-sample"
  note  = "existing code, issues, or PRs cover the work"
  state = "covered"
  same_paths = [
    "internal/service/uxc/account_customizations.go",
  ]
}

case "item-partial-networkmanager-2026-10-22" {
  item  = "aws-sdk-go-v2/networkmanager/release-2026-10-22"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "tracker #50613 covers the launch, including nat_gateway_rules"
  state = "covered"
  same  = [50613, 50689, 50690, 50700]
  different = [50669, 50672, 50683]
}

case "item-partial-s3-2026-09-08" {
  item  = "aws-sdk-go-v2/s3/release-2026-09-08"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "tracker #49909 covers object lock variable retention"
  state = "covered"
  same  = [49909, 50220]
}

case "item-partial-dynamodb-2026-08-04" {
  item  = "aws-sdk-go-v2/dynamodb/release-2026-08-04"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "tracker #49350 covers vector search, including vector index arguments"
  state = "covered"
  same  = [49350, 49375]
}

case "item-partial-ec2-2026-08-04" {
  item  = "aws-sdk-go-v2/ec2/release-2026-08-04"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "application status check suppression has no code or issue"
  state = "partial"
  same  = [49487, 49490, 49391]
}

case "item-partial-configservice-2026-07-07" {
  item  = "aws-sdk-go-v2/configservice/release-2026-07-07"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "configuration recorder connector_arn and scope_configuration have no code or issue"
  state = "partial"
  same  = [49559]
  same_paths = [
    "internal/service/configservice/connector.go",
  ]
}

case "item-partial-securityhub-2026-07-07" {
  item  = "aws-sdk-go-v2/securityhub/release-2026-07-07"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "resource_owner_* arguments have no code or issue"
  state = "partial"
  same  = [49503, 49568, 49560]
  different = [49559]
  same_paths = [
    "internal/service/securityhub/feature_v2.go",
  ]
}

case "item-partial-cloudformation-2026-06-30" {
  item  = "aws-sdk-go-v2/cloudformation/release-2026-06-30"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "tracker #48728 covers Express mode, including deployment_config"
  state = "covered"
  same  = [48728]
}

case "item-partial-eks-2026-06-30" {
  item  = "aws-sdk-go-v2/eks/release-2026-06-30"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "tracker #48751 covers version rollback"
  state = "covered"
  same  = [48751]
}

case "item-partial-cloudwatchlogs-2026-06-22" {
  item  = "aws-sdk-go-v2/cloudwatchlogs/release-2026-06-22"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "tracker #48547 covers syslog ingestion"
  state = "covered"
  same  = [48547]
}

case "item-partial-bedrockagentcorecontrol-2026-06-17" {
  item  = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-06-17"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "four new arguments have no code; open PRs #48711, #48677, #48875 cover three, not cited"
  state = "partial"
  same  = [48791, 48496, 48654, 48661, 48710, 48711, 48818, 48875, 48903]
  different = [48699]
}

case "item-partial-s3-2026-06-16" {
  item  = "aws-sdk-go-v2/s3/release-2026-06-16"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "tracker #48444 covers object annotations"
  state = "covered"
  same  = [48444, 50121]
}

case "item-partial-sesv2-2026-05-29" {
  item  = "aws-sdk-go-v2/sesv2/release-2026-05-29"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "#49357 and #50861 cover tenant suppression attributes"
  state = "covered"
  same  = [49357, 50861, 48236]
}

case "item-partial-rds-2026-03-24" {
  item  = "aws-sdk-go-v2/rds/release-2026-03-24"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "tracker #47117 covers express configuration"
  state = "covered"
  same  = [47117]
}

case "item-partial-bedrockagentcorecontrol-2025-12-02" {
  item  = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2025-12-02"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "episodic memory strategy arguments have no code or issue"
  state = "partial"
  same  = [47108, 47209, 47957, 47964, 47971, 45599, 47589]
  same_paths = [
    "internal/service/bedrockagentcore/evaluator.go",
    "internal/service/bedrockagentcore/gateway.go",
    "internal/service/bedrockagentcore/online_evaluation_config.go",
    "internal/service/bedrockagentcore/policy.go",
    "internal/service/bedrockagentcore/policy_engine.go",
    "internal/service/bedrockagentcore/resource_policy.go",
  ]
}

case "item-partial-lambda-2025-12-02" {
  item  = "aws-sdk-go-v2/lambda/release-2025-12-02"
  as_of = "2026-11-13T19:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "tracker #45354 covers durable functions; durable_execution_name is an invoke parameter"
  state = "covered"
  same  = [45354, 45359]
  same_paths = [
    "internal/service/lambda/function.go",
  ]
  different = [45800]
}

# --- blog
# Blog posts linked from provider issues created since 2025-11-18, each mapped by hand to the SDK item the issue
# tracks. Any listed post in the top 5 of the item's blog posts (brief's list) passes.

case "blog-eks-2025-12-01" {
  item = "aws-sdk-go-v2/eks/release-2025-12-01"
  kind = "blog"
  note = "#45324"
  blog = ["https://aws.amazon.com/blogs/aws/announcing-amazon-eks-capabilities-for-workload-orchestration-and-cloud-resource-management/"]
}

case "blog-lambda-2025-12-01" {
  item = "aws-sdk-go-v2/lambda/release-2025-12-01"
  kind = "blog"
  note = "#45332"
  blog = ["https://aws.amazon.com/blogs/aws/introducing-aws-lambda-managed-instances-serverless-simplicity-with-ec2-flexibility/"]
}

case "blog-bedrockagentcorecontrol-2025-12-02" {
  item = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2025-12-02"
  kind = "blog"
  note = "#46878"
  blog = ["https://aws.amazon.com/blogs/machine-learning/streamline-ai-agent-tool-interactions-connect-api-gateway-to-agentcore-gateway-with-mcp/"]
}

case "blog-fsx-2025-12-02" {
  item = "aws-sdk-go-v2/fsx/release-2025-12-02"
  kind = "blog"
  note = "#45362"
  blog = ["https://aws.amazon.com/blogs/aws/amazon-fsx-for-netapp-ontap-now-integrates-with-amazon-s3-for-seamless-data-access/"]
}

case "blog-lambda-2025-12-02" {
  item = "aws-sdk-go-v2/lambda/release-2025-12-02"
  kind = "blog"
  note = "#45354"
  blog = ["https://aws.amazon.com/blogs/aws/build-multi-step-applications-and-ai-workflows-with-aws-lambda-durable-functions/"]
}

case "blog-s3control-2025-12-02" {
  item = "aws-sdk-go-v2/s3control/release-2025-12-02"
  kind = "blog"
  note = "#46851"
  blog = ["https://aws.amazon.com/blogs/aws/amazon-s3-storage-lens-adds-performance-metrics-support-for-billions-of-prefixes-and-export-to-s3-tables/"]
}

case "blog-s3tables-2025-12-02" {
  item = "aws-sdk-go-v2/s3tables/release-2025-12-02"
  kind = "blog"
  note = "#45353, #45361, #45586"
  blog = ["https://aws.amazon.com/blogs/aws/announcing-replication-support-and-intelligent-tiering-for-amazon-s3-tables/"]
}

case "blog-sagemaker-2025-12-02" {
  item = "aws-sdk-go-v2/sagemaker/release-2025-12-02"
  kind = "blog"
  note = "#46194"
  blog = ["https://aws.amazon.com/blogs/machine-learning/scaling-mlflow-for-enterprise-ai-whats-new-in-sagemaker-ai-with-mlflow/"]
}

case "blog-s3-2026-01-28" {
  item = "aws-sdk-go-v2/s3/release-2026-01-28"
  kind = "blog"
  note = "#46261"
  blog = ["https://aws.amazon.com/blogs/aws/aws-weekly-roundup-amazon-bedrock-agent-workflows-amazon-sagemaker-private-connectivity-and-more-february-2-2026/"]
}

case "blog-cloudfront-2026-02-02" {
  item = "aws-sdk-go-v2/cloudfront/release-2026-02-02"
  kind = "blog"
  note = "#46360"
  blog = ["https://aws.amazon.com/blogs/networking-and-content-delivery/amazon-cloudfront-now-supports-mtls-authentication-to-origins/"]
}

case "blog-s3-2026-03-12" {
  item = "aws-sdk-go-v2/s3/release-2026-03-12"
  kind = "blog"
  note = "#46902, #46962, #47073"
  blog = ["https://aws.amazon.com/blogs/aws/introducing-account-regional-namespaces-for-amazon-s3-general-purpose-buckets/"]
}

case "blog-rds-2026-03-24" {
  item = "aws-sdk-go-v2/rds/release-2026-03-24"
  kind = "blog"
  note = "#47117"
  blog = ["https://aws.amazon.com/blogs/aws/announcing-amazon-aurora-postgresql-serverless-database-creation-in-seconds/"]
}

case "blog-ecs-2026-04-01" {
  item = "aws-sdk-go-v2/ecs/release-2026-04-01"
  kind = "blog"
  note = "#47200"
  blog = ["https://aws.amazon.com/blogs/aws/announcing-managed-daemon-support-for-amazon-ecs-managed-instances/"]
}

case "blog-s3files-2026-04-07" {
  item = "aws-sdk-go-v2/s3files/release-2026-04-07"
  kind = "blog"
  note = "#47324"
  blog = ["https://aws.amazon.com/blogs/aws/launching-s3-files-making-s3-buckets-accessible-as-file-systems/"]
}

case "blog-bedrockagentcorecontrol-2026-04-09" {
  item = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-04-09"
  kind = "blog"
  note = "#48501"
  blog = ["https://aws.amazon.com/blogs/machine-learning/the-future-of-managing-agents-at-scale-aws-agent-registry-now-in-preview/"]
}

case "blog-interconnect-2026-04-13" {
  item = "aws-sdk-go-v2/interconnect/release-2026-04-13"
  kind = "blog"
  note = "#47458"
  blog = ["https://aws.amazon.com/blogs/aws/aws-interconnect-is-now-generally-available-with-a-new-option-to-simplify-last-mile-connectivity/"]
}

case "blog-ec2-2026-04-20" {
  item = "aws-sdk-go-v2/ec2/release-2026-04-20"
  kind = "blog"
  note = "#47627"
  blog = ["https://aws.amazon.com/blogs/networking-and-content-delivery/introducing-aws-client-vpn-native-aws-transit-gateway-attachment/"]
}

case "blog-cloudfront-2026-04-29" {
  item = "aws-sdk-go-v2/cloudfront/release-2026-04-29"
  kind = "blog"
  note = "#47865"
  blog = ["https://aws.amazon.com/blogs/networking-and-content-delivery/manage-caches-with-precision-using-amazon-cloudfront-invalidation-by-cache-tag/"]
}

case "blog-sagemaker-2026-04-30" {
  item = "aws-sdk-go-v2/sagemaker/release-2026-04-30"
  kind = "blog"
  note = "#48469"
  blog = ["https://aws.amazon.com/blogs/machine-learning/capacity-aware-inference-automatic-instance-fallback-for-sagemaker-ai-endpoints/"]
}

case "blog-opensearchserverless-2026-05-28" {
  item = "aws-sdk-go-v2/opensearchserverless/release-2026-05-28"
  kind = "blog"
  note = "#48113, #48183"
  blog = [
    "https://aws.amazon.com/blogs/aws/introducing-the-next-generation-of-amazon-opensearch-serverless-for-building-your-agentic-ai-applications/",
    "https://aws.amazon.com/blogs/big-data/the-next-generation-of-amazon-opensearch-serverless-built-from-the-ground-up-for-agents/",
  ]
}

case "blog-resiliencehubv2-2026-05-28" {
  item = "aws-sdk-go-v2/resiliencehubv2/release-2026-05-28"
  kind = "blog"
  note = "#48122"
  blog = ["https://aws.amazon.com/blogs/aws/introducing-the-next-generation-of-aws-resilience-hub-for-generative-ai-based-sre-resilience-journey/"]
}

case "blog-elasticache-2026-06-02" {
  item = "aws-sdk-go-v2/elasticache/release-2026-06-02"
  kind = "blog"
  note = "#48228"
  blog = ["https://aws.amazon.com/blogs/database/announcing-durability-for-amazon-elasticache/"]
}

case "blog-wafv2-2026-06-15" {
  item = "aws-sdk-go-v2/wafv2/release-2026-06-15"
  kind = "blog"
  note = "#48418"
  blog = ["https://aws.amazon.com/blogs/aws/aws-waf-adds-ai-traffic-monetization-capability-to-help-content-owners-charge-ai-bots-for-content-access/"]
}

case "blog-s3-2026-06-16" {
  item = "aws-sdk-go-v2/s3/release-2026-06-16"
  kind = "blog"
  note = "#48444"
  blog = ["https://aws.amazon.com/blogs/aws/amazon-s3-annotations-attach-rich-queryable-context-directly-to-your-objects/"]
}

case "blog-mq-2026-06-17" {
  item = "aws-sdk-go-v2/mq/release-2026-06-17"
  kind = "blog"
  note = "#48487"
  blog = ["https://aws.amazon.com/blogs/big-data/introducing-private-networking-for-amazon-mq-for-rabbitmq/"]
}

case "blog-ecs-2026-06-18" {
  item = "aws-sdk-go-v2/ecs/release-2026-06-18"
  kind = "blog"
  note = "#48669"
  blog = ["https://aws.amazon.com/blogs/aws/amazon-ecs-introduces-new-high-resolution-metrics-for-faster-service-auto-scaling/"]
}

case "blog-eks-2026-06-18" {
  item = "aws-sdk-go-v2/eks/release-2026-06-18"
  kind = "blog"
  note = "#48470"
  blog = ["https://aws.amazon.com/blogs/containers/amazon-eks-now-supports-control-plane-egress-through-your-vpc/"]
}

case "blog-lambdamicrovms-2026-06-22" {
  item = "aws-sdk-go-v2/lambdamicrovms/release-2026-06-22"
  kind = "blog"
  note = "#48526"
  blog = ["https://aws.amazon.com/blogs/aws/run-isolated-sandboxes-with-full-lifecycle-control-aws-lambda-introduces-microvms/"]
}

case "blog-acm-2026-06-30" {
  item = "aws-sdk-go-v2/acm/release-2026-06-30"
  kind = "blog"
  note = "#48727"
  blog = ["https://aws.amazon.com/blogs/aws/automate-public-tls-certificate-issuance-with-acme-support-in-aws-certificate-manager/"]
}

case "blog-cloudformation-2026-06-30" {
  item = "aws-sdk-go-v2/cloudformation/release-2026-06-30"
  kind = "blog"
  note = "#48728"
  blog = ["https://aws.amazon.com/blogs/aws/accelerate-your-infrastructure-deployments-by-up-to-4x-with-aws-cloudformation-express-mode/"]
}

case "blog-eks-2026-06-30" {
  item = "aws-sdk-go-v2/eks/release-2026-06-30"
  kind = "blog"
  note = "#48751"
  blog = [
    "https://aws.amazon.com/blogs/aws/upgrade-amazon-eks-clusters-with-confidence-using-kubernetes-version-rollbacks/",
    "https://aws.amazon.com/blogs/containers/announcing-amazon-eks-rollback-for-safe-and-reliable-management-of-cluster-upgrades/",
  ]
}

case "blog-elasticloadbalancingv2-2026-07-15" {
  item = "aws-sdk-go-v2/elasticloadbalancingv2/release-2026-07-15"
  kind = "blog"
  note = "#49368"
  blog = ["https://aws.amazon.com/blogs/networking-and-content-delivery/consolidate-dual-stack-architectures-with-listener-rules-for-network-load-balancer/"]
}

case "blog-dynamodb-2026-08-04" {
  item = "aws-sdk-go-v2/dynamodb/release-2026-08-04"
  kind = "blog"
  note = "#49350"
  blog = ["https://aws.amazon.com/blogs/aws/amazon-dynamodb-now-supports-real-time-vector-search-at-any-scale/"]
}

case "blog-bedrockagentcorecontrol-2026-08-06" {
  item = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-08-06"
  kind = "blog"
  note = "#49344, #49352"
  blog = [
    "https://aws.amazon.com/blogs/machine-learning/configure-rate-limits-for-ai-traffic-on-agentcore-gateway/",
    "https://aws.amazon.com/blogs/aws/runtime-instances-persistent-compute-for-production-ai-agents-on-amazon-bedrock-agentcore/",
  ]
}

case "blog-s3-2026-08-06" {
  item = "aws-sdk-go-v2/s3/release-2026-08-06"
  kind = "blog"
  note = "#49351"
  blog = ["https://aws.amazon.com/blogs/storage/access-amazon-s3-backup-data-directly-using-s3-access-points-in-aws-backup/"]
}

case "blog-eks-2026-08-11" {
  item = "aws-sdk-go-v2/eks/release-2026-08-11"
  kind = "blog"
  note = "#49411"
  blog = ["https://aws.amazon.com/blogs/containers/introducing-advanced-kubernetes-control-plane-configuration-in-amazon-eks/"]
}

case "blog-odb-2026-08-12" {
  item = "aws-sdk-go-v2/odb/release-2026-08-12"
  kind = "blog"
  note = "#49464"
  blog = ["https://aws.amazon.com/blogs/database/introducing-oracle-exadata-on-exascale-for-oracle-ai-databaseaws/"]
}

case "blog-redshift-2026-08-19" {
  item = "aws-sdk-go-v2/redshift/release-2026-08-19"
  kind = "blog"
  note = "#49640"
  blog = ["https://aws.amazon.com/blogs/big-data/long-term-system-tables-retention-in-amazon-redshift-with-amazon-s3-tables/"]
}

case "blog-kinesis-2026-08-31" {
  item = "aws-sdk-go-v2/kinesis/release-2026-08-31"
  kind = "blog"
  note = "#49792"
  blog = ["https://aws.amazon.com/blogs/big-data/deliver-real-time-data-to-streaming-tables-for-apache-iceberg-with-amazon-kinesis-data-streams/"]
}

case "blog-bedrockagentcorecontrol-2026-09-03" {
  item = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-09-03"
  kind = "blog"
  note = "#49882"
  blog = ["https://aws.amazon.com/blogs/machine-learning/manage-end-user-oauth-consent-for-ai-agents-with-amazon-bedrock-agentcore/"]
}

case "blog-s3-2026-09-08" {
  item = "aws-sdk-go-v2/s3/release-2026-09-08"
  kind = "blog"
  note = "#49909"
  blog = ["https://aws.amazon.com/blogs/storage/flexibly-control-amazon-s3-object-lock-retention-based-on-real-business-events/"]
}

case "blog-bedrockagentcorecontrol-2026-09-15" {
  item = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-09-15"
  kind = "blog"
  note = "#50244"
  blog = ["https://aws.amazon.com/blogs/machine-learning/the-new-agentcore-runtime-elastic-optimized-and-consistently-fast-starts/"]
}

case "blog-elasticbeanstalk-2026-09-16" {
  item = "aws-sdk-go-v2/elasticbeanstalk/release-2026-09-16"
  kind = "blog"
  note = "#50064"
  blog = ["https://aws.amazon.com/blogs/aws/aws-elastic-beanstalk-introduces-cluster-mode/"]
}

case "blog-cloudwatchomni-2026-09-22" {
  item = "aws-sdk-go-v2/cloudwatchomni/release-2026-09-22"
  kind = "blog"
  note = "#50218"
  blog = [
    "https://aws.amazon.com/blogs/aws/introducing-amazon-cloudwatch-omni-ai-powered-observability-for-generative-ai-and-agentic-workloads/",
    "https://aws.amazon.com/blogs/aws/introducing-amazon-cloudwatch-omni-collaborative-ai-powered-observability-for-your-applications/",
  ]
}

case "blog-eventbridgev2-2026-09-24" {
  item = "aws-sdk-go-v2/eventbridgev2/release-2026-09-24"
  kind = "blog"
  note = "#50154"
  blog = ["https://aws.amazon.com/blogs/aws/introducing-enhanced-custom-event-buses-in-amazon-eventbridge-for-enterprise-scale-event-driven-applications/"]
}

case "blog-lambdaweb-2026-10-12" {
  item = "aws-sdk-go-v2/lambdaweb/release-2026-10-12"
  kind = "blog"
  note = "#50429"
  blog = ["https://aws.amazon.com/blogs/aws/announcing-aws-lambda-web-functions-for-fast-consistent-web-app-performance-anywhere/"]
}

case "blog-ecs-2026-10-20" {
  item = "aws-sdk-go-v2/ecs/release-2026-10-20"
  kind = "blog"
  note = "#50573"
  blog = ["https://aws.amazon.com/blogs/aws/introducing-amazon-ecs-gateway-a-fully-managed-ingress-solution-for-ecs-services/"]
}

case "blog-kinesisanalyticsv2-2026-11-11" {
  item = "aws-sdk-go-v2/kinesisanalyticsv2/release-2026-11-11"
  kind = "blog"
  note = "#51073"
  blog = ["https://aws.amazon.com/blogs/big-data/introducing-enhanced-snapshots-for-amazon-managed-service-for-apache-flink/"]
}

case "blog-dsql-2026-11-16" {
  item = "aws-sdk-go-v2/dsql/release-2026-11-16"
  kind = "blog"
  note = "#51095"
  blog = ["https://aws.amazon.com/blogs/database/use-query-statistics-to-find-slow-and-expensive-queries-in-aurora-dsql/"]
}

case "blog-lambda-2026-11-16" {
  item = "aws-sdk-go-v2/lambda/release-2026-11-16"
  kind = "blog"
  note = "#51046"
  blog = ["https://aws.amazon.com/blogs/aws/aws-lambda-now-supports-gpu-instances-for-event-functions-on-lambda-managed-instances/"]
}

case "blog-sagemaker-2026-11-16" {
  item = "aws-sdk-go-v2/sagemaker/release-2026-11-16"
  kind = "blog"
  note = "#51090"
  blog = ["https://aws.amazon.com/blogs/machine-learning/how-salesforce-is-advancing-global-scale-model-serving-with-cross-region-inference-routing-in-amazon-sagemaker-ai/"]
}

# --- posts
# Blog posts from 2026-11-02 to 2026-11-19 decided in the 2026-11-19 coverage pass: the 104 launch posts and the 8
# other posts with a decision or an issue. Post cases reconcile the post as `avizor posts` does and ignore decisions.
# A post with work must be significant. items are the SDK items a post's issues track: the items decided with those
# issues, the releases the issues cite (a "Release YYYY-MM-DD" link or an aws-sdk-go-v2 commit or tag), or, for 9
# posts whose issues cite none, the item found by hand in the release notes. 4 posts with work have no item: Systems
# Manager for SAP and the two cross-partition posts have no SDK change, and the Infoblox preview has none yet. Post cases need pulled blog posts and announcements: run
# `avizor pull aws-blogs --since 365d` and `avizor pull aws-whats-new --since 365d` first.

case "post-aws-weekly-roundup-gpt-6-1-terra-on-bedrock-step-f" {
  post  = "https://aws.amazon.com/blogs/aws/aws-weekly-roundup-gpt-6-1-terra-on-bedrock-step-functions-as-agent-tools-and-more-november-2-2026/"
  kind  = "post-no-work"
  note  = "weekly roundup; its launches have their own posts and announcements"
  work  = false
}

case "post-introducing-queue-consumption-mode-for-apache-kafk" {
  post  = "https://aws.amazon.com/blogs/compute/introducing-queue-consumption-mode-for-apache-kafka-in-aws-lambda/"
  kind  = "post-covered"
  note  = "labeled in the coverage pass"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/lambda/release-2026-10-30"]
  expect {
    number = 50775
  }
  same  = [50778]
}

case "post-aws-contributes-a-large-transaction-binary-log-opt" {
  post  = "https://aws.amazon.com/blogs/database/aws-contributes-a-large-transaction-binary-log-optimization-to-mysql/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-inside-a-successful-aws-european-sovereign-cloud-e" {
  post  = "https://aws.amazon.com/blogs/security/inside-a-successful-aws-european-sovereign-cloud-exercise-to-demonstrate-independent-operation/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-deep-dive-auto-scaling-response-times-on-amazon-ec" {
  post  = "https://aws.amazon.com/blogs/containers/deep-dive-auto-scaling-response-times-on-amazon-ecs/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-introducing-india-based-inference-for-kimi-k3-on-a" {
  post  = "https://aws.amazon.com/blogs/machine-learning/introducing-india-based-inference-for-kimi-k3-on-amazon-bedrock/"
  kind  = "post-no-work"
  note  = "model availability"
  work  = false
}

case "post-find-your-logging-gaps-before-they-become-complian" {
  post  = "https://aws.amazon.com/blogs/mt/find-your-logging-gaps-before-they-become-compliance-gaps-with-cloudtrail-data-event-coverage/"
  kind  = "post-no-work"
  note  = "no new resource or argument"
  work  = false
}

case "post-tag-editor-moves-to-aws-resource-explorer-bulk-tag" {
  post  = "https://aws.amazon.com/blogs/mt/tag-editor-moves-to-aws-resource-explorer-bulk-tag-resources-across-regions/"
  kind  = "post-no-work"
  note  = "no new resource or argument"
  work  = false
}

case "post-introducing-change-based-throttling-for-amazon-rou" {
  post  = "https://aws.amazon.com/blogs/networking-and-content-delivery/introducing-change-based-throttling-for-amazon-route-53-apis/"
  kind  = "post-no-work"
  note  = "no new resource or argument"
  work  = false
}

case "post-amazon-s3-tables-now-offer-managed-migration-of-ap" {
  post  = "https://aws.amazon.com/blogs/aws/amazon-s3-tables-now-offer-managed-migration-of-apache-hive-tables-to-apache-iceberg/"
  kind  = "post-no-work"
  note  = "no new resource or argument"
  work  = false
}

case "post-plan-and-measure-ec2-flexibility-with-amazon-ec2-c" {
  post  = "https://aws.amazon.com/blogs/compute/plan-and-measure-ec2-flexibility-with-amazon-ec2-capacity-manager/"
  kind  = "post-no-work"
  note  = "supportability scores and metrics are read-only; no resource"
  work  = false
}

case "post-introducing-bulk-put-items-for-amazon-dynamodb-loa" {
  post  = "https://aws.amazon.com/blogs/database/introducing-bulk-put-items-for-amazon-dynamodb-load-data-from-amazon-s3-into-existing-tables-at-scale/"
  kind  = "post-no-work"
  note  = "no new resource or argument"
  work  = false
}

case "post-introducing-presigned-url-downloads-in-the-aws-sdk" {
  post  = "https://aws.amazon.com/blogs/developer/introducing-presigned-url-downloads-in-the-aws-sdk-for-java-2-x/"
  kind  = "post-no-work"
  note  = "SDK or developer tooling"
  work  = false
}

case "post-introducing-device-posture-assessment-for-aws-clie" {
  post  = "https://aws.amazon.com/blogs/networking-and-content-delivery/introducing-device-posture-assessment-for-aws-client-vpn/"
  kind  = "post-gap"
  note  = "filed afterward as #51133, #51134"
  as_of = "2026-11-19T19:15:00Z"
  state = "open"
  work  = true
  items = ["aws-sdk-go-v2/ec2/release-2026-09-28"]
}

case "post-introducing-tunnel-endpoints-for-private-access-to" {
  post  = "https://aws.amazon.com/blogs/networking-and-content-delivery/introducing-tunnel-endpoints-for-private-access-to-network-segments/"
  kind  = "post-covered"
  note  = "decided as a duplicate; nothing links the post or its announcement"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/vpclattice/release-2026-09-17"]
  expect {
    number = 50087
  }
  expect {
    number = 50553
  }
}

case "post-aws-systems-manager-for-sap-now-supports-sap-hana" {
  post  = "https://aws.amazon.com/blogs/awsforsap/aws-systems-manager-for-sap-now-supports-sap-hana-scale-out-deployments/"
  kind  = "post-covered"
  note  = "decided as a duplicate; nothing links the post or its announcement"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  expect {
    number = 39925
  }
}

case "post-sagemaker-inference-now-supports-multi-instance-gp" {
  post  = "https://aws.amazon.com/blogs/machine-learning/sagemaker-inference-now-supports-multi-instance-gpu-to-maximize-gpu-utilization-for-model-endpoints/"
  kind  = "post-gap"
  note  = "filed afterward as #51138, #51139"
  as_of = "2026-11-19T19:15:00Z"
  state = "open"
  work  = true
  items = ["aws-sdk-go-v2/sagemaker/release-2026-10-30"]
}

case "post-aws-weekly-roundup-agentcore-runtime-v2-amazon-dyn" {
  post  = "https://aws.amazon.com/blogs/aws/aws-weekly-roundup-agentcore-runtime-v2-amazon-dynamodb-bulk-put-items-and-more-november-9-2026/"
  kind  = "post-no-work"
  note  = "weekly roundup; its launches have their own posts and announcements"
  work  = false
}

case "post-amazon-athena-introduces-system-tables-for-query-e" {
  post  = "https://aws.amazon.com/blogs/big-data/amazon-athena-introduces-system-tables-for-query-execution-observability/"
  kind  = "post-covered"
  note  = "the issue links the post or its announcement"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/athena/release-2026-11-06"]
  expect {
    number = 50887
  }
  expect {
    number = 50893
  }
}

case "post-assess-and-track-your-amazon-redshift-ra3-to-rg-mo" {
  post  = "https://aws.amazon.com/blogs/big-data/assess-and-track-your-amazon-redshift-ra3-to-rg-modernization-with-cudos/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-introducing-the-workday-data-cloud-integration-wit" {
  post  = "https://aws.amazon.com/blogs/big-data/introducing-the-workday-data-cloud-integration-with-aws/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-aws-nitro-sandboxes-hardware-enforced-workload-iso" {
  post  = "https://aws.amazon.com/blogs/containers/aws-nitro-sandboxes-hardware-enforced-workload-isolation-on-amazon-eks/"
  kind  = "post-covered"
  note  = "labeled in the coverage pass"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/ecs/release-2026-11-09"]
  expect {
    number = 50875
  }
  same  = [50971, 50973]
}

case "post-introducing-claude-fable-5-2-on-aws" {
  post  = "https://aws.amazon.com/blogs/machine-learning/introducing-claude-fable-5-2-on-aws/"
  kind  = "post-no-work"
  note  = "model availability"
  work  = false
}

case "post-nvidia-nemotron-3-5-super-vl-is-now-available-in-a" {
  post  = "https://aws.amazon.com/blogs/machine-learning/nvidia-nemotron-3-5-super-vl-is-now-available-in-amazon-sagemaker-jumpstart/"
  kind  = "post-no-work"
  note  = "model availability"
  work  = false
}

case "post-professional-work-deserves-professional-tools-meet" {
  post  = "https://aws.amazon.com/blogs/machine-learning/professional-work-deserves-professional-tools-meet-aws-quick/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-simplify-cross-partition-access-with-aws-iam-outbo" {
  post  = "https://aws.amazon.com/blogs/security/simplify-cross-partition-access-with-aws-iam-outbound-identity-federation/"
  kind  = "post-covered"
  note  = "the issue links the post or its announcement"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  expect {
    number = 51078
  }
}

case "post-nitro-sandboxes-hardware-isolation-for-every-eks-p" {
  post  = "https://aws.amazon.com/blogs/compute/nitro-sandboxes-hardware-isolation-for-every-eks-pod-ecs-task-and-ec2-workload/"
  kind  = "post-covered"
  note  = "labeled in the coverage pass"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/ecs/release-2026-11-09"]
  expect {
    number = 50875
  }
  same  = [50971, 50973]
}

case "post-updated-default-retry-behavior-for-aws-sdks-and-to" {
  post  = "https://aws.amazon.com/blogs/developer/updated-default-retry-behavior-for-aws-sdks-and-tools/"
  kind  = "post-no-work"
  note  = "SDK or developer tooling"
  work  = false
  same  = [50905]
}

case "post-attendees-guide-to-aws-global-infrastructure-and-s" {
  post  = "https://aws.amazon.com/blogs/infrastructure-sustainability/attendees-guide-to-aws-global-infrastructure-and-sustainability-at-aws-reinvent-2026/"
  kind  = "post-no-work"
  note  = "event guide"
  work  = false
}

case "post-the-agent-evaluation-playbook-built-in-deepeval-an" {
  post  = "https://aws.amazon.com/blogs/machine-learning/the-agent-evaluation-playbook-built-in-deepeval-and-autoeval-on-agentcore/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-aws-refreshes-processunity-global-risk-exchange-as" {
  post  = "https://aws.amazon.com/blogs/security/aws-refreshes-processunity-global-risk-exchange-assessment-to-enhance-customers-third-party-due-diligence/"
  kind  = "post-no-work"
  note  = "company, Region, or program news"
  work  = false
}

case "post-digital-sovereignty-at-reinvent-2026-sessions-you" {
  post  = "https://aws.amazon.com/blogs/security/digital-sovereignty-at-reinvent-2026-sessions-you-wont-want-to-miss/"
  kind  = "post-no-work"
  note  = "event guide"
  work  = false
}

case "post-introducing-aws-billing-conductor-and-aws-billing" {
  post  = "https://aws.amazon.com/blogs/aws-cloud-financial-management/introducing-aws-billing-conductor-and-aws-billing-transfer-views-as-source-views-for-custom-billing-views/"
  kind  = "post-no-work"
  note  = "aws_billing_view source_views takes the new view ARNs; no API change"
  work  = false
}

case "post-test-your-applications-against-aws-locally-with-aw" {
  post  = "https://aws.amazon.com/blogs/aws/test-your-applications-against-aws-locally-with-aws-emulator/"
  kind  = "post-no-work"
  note  = "SDK or developer tooling"
  work  = false
}

case "post-migrate-from-amazon-ec2-to-amazon-elasticache-serv" {
  post  = "https://aws.amazon.com/blogs/database/migrate-from-amazon-ec2-to-amazon-elasticache-serverless-with-zero-downtime/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-migrating-epic-to-aws-returned-185-over-three-year" {
  post  = "https://aws.amazon.com/blogs/industries/migrating-epic-to-aws-returned-185-over-three-years-compared-to-on-premises-deployments/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-icymi-what-landed-for-ai-builders-in-october-2026" {
  post  = "https://aws.amazon.com/blogs/machine-learning/icymi-what-landed-for-ai-builders-in-october-2026/"
  kind  = "post-no-work"
  note  = "no new resource or argument"
  work  = false
}

case "post-introducing-kimi-k3-1-pro-on-amazon-bedrock" {
  post  = "https://aws.amazon.com/blogs/machine-learning/introducing-kimi-k3-1-pro-on-amazon-bedrock/"
  kind  = "post-no-work"
  note  = "model availability"
  work  = false
}

case "post-introducing-the-web-search-api-on-amazon-bedrock-a" {
  post  = "https://aws.amazon.com/blogs/machine-learning/introducing-the-web-search-api-on-amazon-bedrock-agentcore/"
  kind  = "post-no-work"
  note  = "API call with no resources to create"
  work  = false
}

case "post-managed-cross-region-disaster-recovery-for-amazon" {
  post  = "https://aws.amazon.com/blogs/big-data/managed-cross-region-disaster-recovery-for-amazon-opensearch-service/"
  kind  = "post-covered"
  note  = "decided as a duplicate; nothing links the post or its announcement"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/opensearch/release-2026-10-28"]
  expect {
    number = 50859
  }
}

case "post-from-vdi-to-workspaces-for-ai-agents-whats-next-fo" {
  post  = "https://aws.amazon.com/blogs/desktop-and-application-streaming/from-vdi-to-workspaces-for-ai-agents-whats-next-for-amazon-workspaces-at-reinvent-2026/"
  kind  = "post-no-work"
  note  = "event guide"
  work  = false
}

case "post-announcing-aws-sdk-for-net-4-1" {
  post  = "https://aws.amazon.com/blogs/developer/announcing-aws-sdk-for-net-4-1/"
  kind  = "post-no-work"
  note  = "SDK or developer tooling"
  work  = false
}

case "post-deploy-frontier-ai-models-on-aws-trainium-with-sgl" {
  post  = "https://aws.amazon.com/blogs/machine-learning/deploy-frontier-ai-models-on-aws-trainium-with-sglang-neuron/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-run-agents-securely-and-efficiently-with-the-next" {
  post  = "https://aws.amazon.com/blogs/machine-learning/run-agents-securely-and-efficiently-with-the-next-generation-agentcore-runtime/"
  kind  = "post-gap"
  note  = "filed afterward as #51142"
  as_of = "2026-11-19T19:15:00Z"
  state = "open"
  work  = true
  items = ["aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-11-10"]
}

case "post-nfl-and-aws-introduce-next-gen-trends" {
  post  = "https://aws.amazon.com/blogs/media/nfl-and-aws-introduce-next-gen-trends/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-resolving-cross-partition-dependencies-for-soverei" {
  post  = "https://aws.amazon.com/blogs/multicloud/resolving-cross-partition-dependencies-for-sovereign-failover-on-the-aws-european-sovereign-cloud/"
  kind  = "post-covered"
  note  = "the issue links the post or its announcement"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  expect {
    number = 51078
  }
}

case "post-bringing-ai-agents-closer-to-sap-whats-new-in-aws" {
  post  = "https://aws.amazon.com/blogs/awsforsap/bringing-ai-agents-closer-to-sap-whats-new-in-aws-for-sap-mcp-server/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-multi-statement-transactions-for-apache-iceberg-ta" {
  post  = "https://aws.amazon.com/blogs/big-data/multi-statement-transactions-for-apache-iceberg-tables-in-amazon-redshift/"
  kind  = "post-no-work"
  note  = "no new resource or argument"
  work  = false
}

case "post-cloud-and-ai-accelerate-game-development-innovatio" {
  post  = "https://aws.amazon.com/blogs/gametech/cloud-and-ai-accelerate-game-development-innovation-at-aws-reinvent-2026/"
  kind  = "post-no-work"
  note  = "event guide"
  work  = false
}

case "post-your-guide-to-aws-cloud-resilience-sessions-at-rei" {
  post  = "https://aws.amazon.com/blogs/mt/your-guide-to-aws-cloud-resilience-sessions-at-reinvent-2026/"
  kind  = "post-no-work"
  note  = "event guide"
  work  = false
}

case "post-monitoring-global-traffic-with-aws-cloud-wan-flow" {
  post  = "https://aws.amazon.com/blogs/networking-and-content-delivery/monitoring-global-traffic-with-aws-cloud-wan-flow-logs/"
  kind  = "post-covered"
  note  = "labeled in the coverage pass"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/ec2/release-2026-11-11"]
  expect {
    number = 51011
  }
  same  = [51023]
}

case "post-built-in-europe-what-500-founders-tell-us-about-sc" {
  post  = "https://aws.amazon.com/blogs/physical-ai/built-in-europe-what-500-founders-tell-us-about-scaling-physical-ai/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-amazon-threat-intelligence-observes-threat-actors" {
  post  = "https://aws.amazon.com/blogs/security/amazon-threat-intelligence-observes-threat-actors-running-cybercrime-campaigns-with-artex-ai-agents/"
  kind  = "post-no-work"
  note  = "company, Region, or program news"
  work  = false
}

case "post-buckets-guide-to-whats-in-store-with-aws-storage-a" {
  post  = "https://aws.amazon.com/blogs/storage/buckets-guide-to-whats-in-store-with-aws-storage-at-reinvent-2026/"
  kind  = "post-no-work"
  note  = "event guide"
  work  = false
}

case "post-ja-canada-launches-generative-ai-with-qalius-and-a" {
  post  = "https://aws.amazon.com/blogs/apn/ja-canada-launches-generative-ai-with-qalius-and-amazon-bedrock/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-announcing-updates-to-the-aws-well-architected-fra" {
  post  = "https://aws.amazon.com/blogs/architecture/announcing-updates-to-the-aws-well-architected-framework-3/"
  kind  = "post-covered"
  note  = "labeled in the coverage pass"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/wellarchitected/release-2026-11-16"]
  expect {
    number = 51057
  }
}

case "post-aws-weekly-roundup-aws-nitro-sandboxes-aws-emulato" {
  post  = "https://aws.amazon.com/blogs/aws/aws-weekly-roundup-aws-nitro-sandboxes-aws-emulator-and-more-november-16-2026/"
  kind  = "post-no-work"
  note  = "weekly roundup; its launches have their own posts and announcements"
  work  = false
}

case "post-aws-marketplace-in-singapore-sgd-support-local-inv" {
  post  = "https://aws.amazon.com/blogs/awsmarketplace/aws-marketplace-in-singapore-sgd-support-local-invoicing-and-gst-compliance/"
  kind  = "post-no-work"
  note  = "company, Region, or program news"
  work  = false
}

case "post-deliver-petabytes-of-apache-kafka-data-to-amazon-s" {
  post  = "https://aws.amazon.com/blogs/big-data/deliver-petabytes-of-apache-kafka-data-to-amazon-s3-at-up-to-60-lower-cost-with-amazon-msk-express-brokers/"
  kind  = "post-covered"
  note  = "decided as a duplicate; nothing links the post or its announcement"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/kafka/release-2026-07-30"]
  expect {
    number = 49266
  }
}

case "post-introducing-enhanced-snapshots-for-amazon-managed" {
  post  = "https://aws.amazon.com/blogs/big-data/introducing-enhanced-snapshots-for-amazon-managed-service-for-apache-flink/"
  kind  = "post-covered"
  note  = "labeled in the coverage pass"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/kinesisanalyticsv2/release-2026-11-11"]
  expect {
    number = 51003
  }
  same  = [51073]
}

case "post-migrate-apache-solr-to-amazon-opensearch-service-w" {
  post  = "https://aws.amazon.com/blogs/big-data/migrate-apache-solr-to-amazon-opensearch-service-with-the-ai-driven-migration-assistant/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-exploring-new-features-of-apache-tinkerpop-3-8-x-i" {
  post  = "https://aws.amazon.com/blogs/database/exploring-new-features-of-apache-tinkerpop-3-8-x-in-amazon-neptune/"
  kind  = "post-no-work"
  note  = "engine or instance type version"
  work  = false
}

case "post-workspaces-for-ai-agents-now-available-on-workspac" {
  post  = "https://aws.amazon.com/blogs/desktop-and-application-streaming/workspaces-for-ai-agents-now-available-on-workspaces-applications-image-builders/"
  kind  = "post-gap"
  note  = "filed afterward as #51131, #51132"
  as_of = "2026-11-19T19:15:00Z"
  state = "open"
  work  = true
  items = ["aws-sdk-go-v2/appstream/release-2026-11-13"]
}

case "post-how-to-make-four-specialist-ai-agents-act-as-one-t" {
  post  = "https://aws.amazon.com/blogs/industries/how-to-make-four-specialist-ai-agents-act-as-one-trusted-financial-advisor/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-customize-answers-per-tenant-in-amazon-bedrock-man" {
  post  = "https://aws.amazon.com/blogs/machine-learning/customize-answers-per-tenant-in-amazon-bedrock-managed-knowledge-base/"
  kind  = "post-covered"
  note  = "the issue links the post or its announcement"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/bedrockagent/release-2026-10-19"]
  expect {
    number = 50992
  }
  expect {
    number = 50993
  }
}

case "post-use-prompt-caching-with-open-weight-models-on-amaz" {
  post  = "https://aws.amazon.com/blogs/machine-learning/use-prompt-caching-with-open-weight-models-on-amazon-bedrock/"
  kind  = "post-no-work"
  note  = "no new resource or argument"
  work  = false
}

case "post-introducing-11-nat-on-aws-transit-gateway-and-aws" {
  post  = "https://aws.amazon.com/blogs/networking-and-content-delivery/introducing-11-nat-on-aws-transit-gateway-and-aws-cloud-wan/"
  kind  = "post-covered"
  note  = "labeled in the coverage pass"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/ec2/release-2026-10-22", "aws-sdk-go-v2/networkmanager/release-2026-10-22"]
  expect {
    number = 50613
  }
  same  = [50669]
}

case "post-introducing-aws-backup-logically-air-gapped-vault" {
  post  = "https://aws.amazon.com/blogs/storage/introducing-aws-backup-logically-air-gapped-vault-support-for-amazon-rds/"
  kind  = "post-no-work"
  note  = "existing logically air-gapped vault and backup plan resources; no API change"
  work  = false
}

case "post-four-continents-four-new-aws-heroes-closing-out-20" {
  post  = "https://aws.amazon.com/blogs/aws/four-continents-four-new-aws-heroes-closing-out-2026/"
  kind  = "post-no-work"
  note  = "company, Region, or program news"
  work  = false
}

case "post-amazon-msk-express-brokers-available-on-aws-gravit" {
  post  = "https://aws.amazon.com/blogs/big-data/amazon-msk-express-brokers-available-on-aws-graviton4-based-m8g-instances/"
  kind  = "post-no-work"
  note  = "engine or instance type version"
  work  = false
}

case "post-reduce-the-complexity-and-cost-of-real-time-proces" {
  post  = "https://aws.amazon.com/blogs/big-data/reduce-the-complexity-and-cost-of-real-time-processing-with-queues-in-amazon-kinesis-data-streams/"
  kind  = "post-covered"
  note  = "labeled in the coverage pass"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/kinesis/release-2026-11-17"]
  expect {
    number = 51120
  }
}

case "post-securing-rest-apis-with-jwt-authorizers-in-amazon" {
  post  = "https://aws.amazon.com/blogs/compute/securing-rest-apis-with-jwt-authorizers-in-amazon-api-gateway/"
  kind  = "post-covered"
  note  = "labeled in the coverage pass"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/apigateway/release-2026-11-17"]
  expect {
    number = 51086
  }
}

case "post-accelerate-your-dynamodb-workloads-with-dynamodb-c" {
  post  = "https://aws.amazon.com/blogs/database/accelerate-your-dynamodb-workloads-with-dynamodb-caching-with-amazon-elasticache-serverless-for-valkey/"
  kind  = "post-covered"
  note  = "labeled in the coverage pass"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/elasticache/release-2026-11-17"]
  expect {
    number = 51117
  }
}

case "post-use-query-statistics-to-find-slow-and-expensive-qu" {
  post  = "https://aws.amazon.com/blogs/database/use-query-statistics-to-find-slow-and-expensive-queries-in-aurora-dsql/"
  kind  = "post-covered"
  note  = "labeled in the coverage pass"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/dsql/release-2026-11-16"]
  expect {
    number = 51095
  }
}

case "post-introducing-smithy-idl-2-1" {
  post  = "https://aws.amazon.com/blogs/developer/introducing-smithy-idl-2-1/"
  kind  = "post-no-work"
  note  = "SDK or developer tooling"
  work  = false
}

case "post-one-call-no-waiting-amazon-connect-health-expands" {
  post  = "https://aws.amazon.com/blogs/industries/one-call-no-waiting-amazon-connect-health-expands-agentic-ai-for-patient-access/"
  kind  = "post-no-work"
  note  = "Connect Health runtime features; service not in the provider"
  work  = false
}

case "post-amazon-sagemaker-ai-real-time-endpoints-now-suppor" {
  post  = "https://aws.amazon.com/blogs/machine-learning/amazon-sagemaker-ai-real-time-endpoints-now-support-kv-cache-aware-routing/"
  kind  = "post-covered"
  note  = "decided as a duplicate; nothing links the post or its announcement"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/sagemaker/release-2026-11-16"]
  expect {
    number = 51090
  }
}

case "post-announcing-ai-data-preparation-capabilities-in-ama" {
  post  = "https://aws.amazon.com/blogs/machine-learning/announcing-ai-data-preparation-capabilities-in-amazon-sagemaker-build-high-quality-datasets-for-model-development-workflows/"
  kind  = "post-no-work"
  note  = "data preparation jobs run from the SDK; no resource"
  work  = false
}

case "post-managed-nvidia-dynamo-on-amazon-sagemaker-hyperpod" {
  post  = "https://aws.amazon.com/blogs/machine-learning/managed-nvidia-dynamo-on-amazon-sagemaker-hyperpod-inference/"
  kind  = "post-no-work"
  note  = "installed with the HyperPod Inference EKS add-on (aws_eks_addon) and configured as Kubernetes custom resources"
  work  = false
}

case "post-introducing-simplified-onboarding-for-aws-waf-bot" {
  post  = "https://aws.amazon.com/blogs/security/introducing-simplified-onboarding-for-aws-waf-bot-control-at-the-targeted-inspection-level/"
  kind  = "post-no-work"
  note  = "managed rule group version and labels; set with the existing managed_rule_group_statement"
  work  = false
}

case "post-using-the-aws-rmit-workbook-and-iso-compliance-gui" {
  post  = "https://aws.amazon.com/blogs/security/using-the-aws-rmit-workbook-and-iso-compliance-guides-to-support-your-bnm-submissions/"
  kind  = "post-no-work"
  note  = "company, Region, or program news"
  work  = false
}

case "post-block-dns-threats-with-infoblox-rules-in-amazon-ro" {
  post  = "https://aws.amazon.com/blogs/architecture/block-dns-threats-with-infoblox-rules-in-amazon-route-53-resolver-dns-firewall/"
  kind  = "post-gap"
  note  = "deferred, preview; no SDK change yet"
  as_of = "2026-11-19T19:15:00Z"
  state = "open"
  work  = true
}

case "post-aws-lambda-now-supports-gpu-instances-for-event-fu" {
  post  = "https://aws.amazon.com/blogs/aws/aws-lambda-now-supports-gpu-instances-for-event-functions-on-lambda-managed-instances/"
  kind  = "post-covered"
  note  = "labeled in the coverage pass"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/lambda/release-2026-11-16"]
  expect {
    number = 51046
  }
  same  = [51048]
}

case "post-introducing-amazon-opensearch-memory-persistent-me" {
  post  = "https://aws.amazon.com/blogs/big-data/introducing-amazon-opensearch-memory-persistent-memory-for-ai-agents/"
  kind  = "post-covered"
  note  = "labeled in the coverage pass"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/opensearchmemory/release-2026-11-16"]
  expect {
    number = 51056
  }
}

case "post-introducing-the-apache-spark-optimization-agent-fo" {
  post  = "https://aws.amazon.com/blogs/big-data/introducing-the-apache-spark-optimization-agent-for-amazon-emr-serverless-and-aws-glue-etl/"
  kind  = "post-no-work"
  note  = "no new resource or argument"
  work  = false
}

case "post-long-term-amazon-redshift-observability-with-datad" {
  post  = "https://aws.amazon.com/blogs/big-data/long-term-amazon-redshift-observability-with-datadog-and-amazon-s3-tables/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-control-your-aws-lambda-runtimes-with-customer-man" {
  post  = "https://aws.amazon.com/blogs/compute/control-your-aws-lambda-runtimes-with-customer-managed-runtimes/"
  kind  = "post-covered"
  note  = "labeled in the coverage pass"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/lambda/release-2026-11-13", "aws-sdk-go-v2/lambdacore/release-2026-11-13"]
  expect {
    number = 51040
  }
  expect {
    number = 51043
  }
  same  = [51041, 51042]
}

case "post-agentic-ccaas-the-new-category-for-contact-center" {
  post  = "https://aws.amazon.com/blogs/contact-center/agentic-ccaas-the-new-category-for-contact-center-platforms-and-why-it-matters/"
  kind  = "post-no-work"
  note  = "company, Region, or program news"
  work  = false
}

case "post-amazon-rds-for-mysql-lts-version-9-7-is-now-genera" {
  post  = "https://aws.amazon.com/blogs/database/amazon-rds-for-mysql-lts-version-9-7-is-now-generally-available/"
  kind  = "post-no-work"
  note  = "engine or instance type version"
  work  = false
}

case "post-announcing-distributed-kv-caching-for-self-hosted" {
  post  = "https://aws.amazon.com/blogs/database/announcing-distributed-kv-caching-for-self-hosted-llms-with-amazon-elasticache/"
  kind  = "post-no-work"
  note  = "client-side library; no API change"
  work  = false
}

case "post-announcing-developer-preview-aws-sdk-for-python-v4" {
  post  = "https://aws.amazon.com/blogs/developer/announcing-developer-preview-aws-sdk-for-python-v4/"
  kind  = "post-no-work"
  note  = "SDK or developer tooling"
  work  = false
}

case "post-announcing-the-developer-preview-of-transfer-manag" {
  post  = "https://aws.amazon.com/blogs/developer/announcing-the-developer-preview-of-transfer-manager-for-amazon-s3-in-the-aws-sdk-for-javascript-v3/"
  kind  = "post-no-work"
  note  = "SDK or developer tooling"
  work  = false
}

case "post-high-throughput-transfer-manager-for-amazon-s3-in" {
  post  = "https://aws.amazon.com/blogs/developer/high-throughput-transfer-manager-for-amazon-s3-in-rust-is-now-generally-available/"
  kind  = "post-no-work"
  note  = "SDK or developer tooling"
  work  = false
}

case "post-physical-ai-production-designer-cell-programming-f" {
  post  = "https://aws.amazon.com/blogs/industries/physical-ai-production-designer-cell-programming-from-weeks-to-hours/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-your-guide-to-retail-and-consumer-goods-at-reinven" {
  post  = "https://aws.amazon.com/blogs/industries/your-guide-to-retail-and-consumer-goods-at-reinvent-2026/"
  kind  = "post-no-work"
  note  = "event guide"
  work  = false
}

case "post-from-reporting-to-reasoning-getting-enterprise-dat" {
  post  = "https://aws.amazon.com/blogs/machine-learning/from-reporting-to-reasoning-getting-enterprise-data-ready-for-ai-agents/"
  kind  = "post-no-work"
  note  = "customer story or how-to guide"
  work  = false
}

case "post-how-salesforce-is-advancing-global-scale-model-ser" {
  post  = "https://aws.amazon.com/blogs/machine-learning/how-salesforce-is-advancing-global-scale-model-serving-with-cross-region-inference-routing-in-amazon-sagemaker-ai/"
  kind  = "post-covered"
  note  = "the issue links the post or its announcement"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/sagemaker/release-2026-11-16"]
  expect {
    number = 51090
  }
  expect {
    number = 51091
  }
  expect {
    number = 51092
  }
}

case "post-introducing-the-amazon-sagemaker-jumpstart-model-l" {
  post  = "https://aws.amazon.com/blogs/machine-learning/introducing-the-amazon-sagemaker-jumpstart-model-leaderboard/"
  kind  = "post-no-work"
  note  = "model availability"
  work  = false
}

case "post-introducing-workload-recovery-and-expanded-infrast" {
  post  = "https://aws.amazon.com/blogs/machine-learning/introducing-workload-recovery-and-expanded-infrastructure-checks-on-amazon-sagemaker-hyperpod/"
  kind  = "post-gap"
  note  = "filed afterward as #51143"
  as_of = "2026-11-19T19:15:00Z"
  state = "open"
  work  = true
  items = ["aws-sdk-go-v2/sagemaker/release-2026-10-26"]
}

case "post-governing-your-ai-workloads-on-aws-at-scale-visibi" {
  post  = "https://aws.amazon.com/blogs/mt/governing-your-ai-workloads-on-aws-at-scale-visibility-controls-and-monitoring/"
  kind  = "post-covered"
  note  = "the issue links the post or its announcement"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/configservice/release-2026-11-17"]
  expect {
    number = 51116
  }
}

case "post-hybrid-dns-with-amazon-route-53-global-resolver-fo" {
  post  = "https://aws.amazon.com/blogs/networking-and-content-delivery/hybrid-dns-with-amazon-route-53-global-resolver-for-private-connections-on-aws-cloud-wan/"
  kind  = "post-covered"
  note  = "decided as a duplicate; nothing links the post or its announcement"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/route53globalresolver/release-2025-12-01"]
  expect {
    number = 45334
  }
}

case "post-introducing-network-calls-in-amazon-cloudfront-fun" {
  post  = "https://aws.amazon.com/blogs/networking-and-content-delivery/introducing-network-calls-in-amazon-cloudfront-functions/"
  kind  = "post-no-work"
  note  = "used in function code; no API change"
  work  = false
}

case "post-new-site-to-site-vpn-connections-will-default-to-r" {
  post  = "https://aws.amazon.com/blogs/networking-and-content-delivery/new-site-to-site-vpn-connections-will-default-to-recommended-cryptography/"
  kind  = "post-no-work"
  note  = "no new resource or argument"
  work  = false
}

case "post-aws-named-a-leader-in-idc-marketscape-for-public-c" {
  post  = "https://aws.amazon.com/blogs/storage/aws-named-a-leader-in-idc-marketscape-for-public-cloud-object-storage/"
  kind  = "post-no-work"
  note  = "company, Region, or program news"
  work  = false
}

case "post-4-year-anniversary-news-about-aws-europe-zurich-re" {
  post  = "https://aws.amazon.com/blogs/alps/4-year-anniversary-news-about-aws-europe-zurich-region/"
  kind  = "post-no-work"
  note  = "company, Region, or program news"
  work  = false
}

case "post-introducing-automatic-version-upgrades-for-aws-glu" {
  post  = "https://aws.amazon.com/blogs/big-data/introducing-automatic-version-upgrades-for-aws-glue-jobs/"
  kind  = "post-gap"
  note  = "filed afterward as #51140"
  as_of = "2026-11-19T19:15:00Z"
  state = "open"
  work  = true
  items = ["aws-sdk-go-v2/glue/release-2026-11-05"]
}

case "post-monitor-the-efficiency-and-availability-of-acceler" {
  post  = "https://aws.amazon.com/blogs/compute/monitor-the-efficiency-and-availability-of-accelerated-computing-instances-with-amazon-ec2-detailed-monitoring-and-performance-status-checks/"
  kind  = "post-gap"
  note  = "filed afterward as #51135, #51136, #51137"
  as_of = "2026-11-19T19:15:00Z"
  state = "open"
  work  = true
  items = ["aws-sdk-go-v2/ec2/release-2026-11-12"]
}

case "post-amazon-elasticache-serverless-turns-three" {
  post  = "https://aws.amazon.com/blogs/database/amazon-elasticache-serverless-turns-three/"
  kind  = "post-no-work"
  note  = "no new resource or argument"
  work  = false
}

case "post-full-fine-tuning-fft-on-sagemaker-ai-serverless-mo" {
  post  = "https://aws.amazon.com/blogs/machine-learning/full-fine-tuning-fft-on-sagemaker-ai-serverless-model-customization/"
  kind  = "post-no-work"
  note  = "no new resource or argument"
  work  = false
}

case "post-introducing-enhanced-observability-in-amazon-sagem" {
  post  = "https://aws.amazon.com/blogs/machine-learning/introducing-enhanced-observability-in-amazon-sagemaker-hyperpod-to-diagnose-gpu-training-issues/"
  kind  = "post-gap"
  note  = "filed afterward as #51143"
  as_of = "2026-11-19T19:15:00Z"
  state = "open"
  work  = true
  items = ["aws-sdk-go-v2/sagemaker/release-2026-10-26"]
}

case "post-polyai-dialog-rsn-1-is-now-on-amazon-sagemaker-jum" {
  post  = "https://aws.amazon.com/blogs/machine-learning/polyai-dialog-rsn-1-is-now-on-amazon-sagemaker-jumpstart/"
  kind  = "post-no-work"
  note  = "model availability"
  work  = false
}

case "post-introducing-resource-context-for-firewall-policies" {
  post  = "https://aws.amazon.com/blogs/networking-and-content-delivery/introducing-resource-context-for-firewall-policies-with-aws-transit-gateway/"
  kind  = "post-covered"
  note  = "decided as a duplicate; nothing links the post or its announcement"
  as_of = "2026-11-19"
  state = "covered"
  work  = true
  items = ["aws-sdk-go-v2/networkfirewall/release-2026-11-16", "aws-sdk-go-v2/networkmanager/release-2026-11-16"]
  expect {
    number = 51064
  }
  expect {
    number = 51066
  }
}

case "item-partial-bedrockagentcorecontrol-2026-11-10" {
  item  = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-11-10"
  as_of = "2026-11-19T20:00:00Z"
  code  = true
  kind  = "item-partial"
  note  = "resourceConfigurations (#80): only #50911, a gateway request, names it, as out of scope; #51142 came later"
  state = "partial"
  same  = [50911, 50972, 51024, 51074]
}

# Posts with no Terraform work that only issues and PRs naming an old operation from the excerpt covered (#93),
# decided as skipped on 2026-11-24. They should be open.

case "post-generic-op-bedrock-claude-india" {
  post  = "https://aws.amazon.com/blogs/machine-learning/amazon-bedrock-expands-claude-model-availability-to-india-cross-region-inference/"
  as_of = "2026-11-24T14:00:00Z"
  kind  = "post-generic-op"
  note  = "model Region expansion; InvokeModel matched 10 Bedrock issues and PRs, and references 6 more"
  state = "open"
}

case "post-generic-op-agentcore-gateway-mcp" {
  post  = "https://aws.amazon.com/blogs/machine-learning/how-agentcore-gateway-supports-the-mcp-2026-07-28-spec/"
  as_of = "2026-11-24T14:00:00Z"
  kind  = "post-generic-op"
  note  = "a new value of supported_versions; UpdateGateway matched 14 gateway issues and PRs"
  state = "open"
}

case "post-generic-op-sagemaker-async-inline" {
  post  = "https://aws.amazon.com/blogs/machine-learning/amazon-sagemaker-ai-async-inference-now-supports-inline-request-payloads/"
  as_of = "2026-11-24T14:00:00Z"
  kind  = "post-generic-op"
  note  = "a runtime change; InvokeEndpointAsync matched 13, mostly SDK bump PRs"
  state = "open"
}

case "post-generic-op-quick-custom-permissions" {
  post  = "https://aws.amazon.com/blogs/machine-learning/automate-user-level-custom-permissions-for-amazon-quick/"
  as_of = "2026-11-24T14:00:00Z"
  kind  = "post-generic-op"
  note  = "already supported; RegisterUser matched 4, 3 of them SDK bump PRs"
  state = "open"
}

# --- decisions: harvested with `avizor harvest` on 2026-12-04 from the decisions of the 2026-11-13 to 2026-12-04
# queue and coverage passes, on a copy of that day's state. Each confident candidate was judged by reading its title
# against the item or post. ecs 2026-10-19 was decided created, but existing work covered it; it's a duplicate case.
#   decision-created       Items decided created: no confident candidate, and the recorded state.
#   decision-duplicate     Items decided duplicate: the covering issue or PR, confident.
#   decision-post-covered  Posts decided duplicate: covered by the issue or PR.
#   decision-post-gap      Posts decided created: open, with work.
#   decision-post-no-work  Posts decided skipped: no work.

case "decision-created-acm-2026-08-13" {
  item      = "aws-sdk-go-v2/acm/release-2026-08-13"
  as_of     = "2026-11-24T18:41:59Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51316"
  state     = "gap"
  unmatched = true
}

case "decision-created-acm-2026-11-29" {
  item      = "aws-sdk-go-v2/acm/release-2026-11-29"
  as_of     = "2026-11-30T15:53:45Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51415"
  state     = "gap"
  unmatched = true
}

case "decision-created-acmpca-2026-12-01-2" {
  item      = "aws-sdk-go-v2/acmpca/release-2026-12-01.2"
  as_of     = "2026-12-02T13:53:57Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-02: filed #51524, #51525, #51526"
  state     = "gap"
  unmatched = true
}

case "decision-created-agentregistry-2026-11-20" {
  item      = "aws-sdk-go-v2/agentregistry/release-2026-11-20"
  as_of     = "2026-11-21T01:21:32Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-21: filed #51205"
  state     = "unimplemented"
  unmatched = true
}

case "decision-created-agentregistrycontrol-2026-09-28" {
  item      = "aws-sdk-go-v2/agentregistrycontrol/release-2026-09-28"
  as_of     = "2026-11-20T16:19:31Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51177"
  state     = "gap"
  unmatched = true
}

case "decision-created-agentregistrycontrol-2026-12-01-2" {
  item      = "aws-sdk-go-v2/agentregistrycontrol/release-2026-12-01.2"
  as_of     = "2026-12-02T13:53:52Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-02: filed #51523"
  state     = "gap"
  unmatched = true
}

case "decision-created-amplifygen3-2026-12-01" {
  item      = "aws-sdk-go-v2/amplifygen3/release-2026-12-01"
  as_of     = "2026-12-01T13:51:43Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-01: filed #51484, #51485, #51486, #51487, #51488, #51489, #51490, #51491, #51492"
  state     = "new_service"
  unmatched = true
}

case "decision-created-apiportal-2026-11-20" {
  item      = "aws-sdk-go-v2/apiportal/release-2026-11-20"
  as_of     = "2026-11-20T22:27:44Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51197"
  state     = "new_service"
  unmatched = true
}

case "decision-created-appmonetization-2026-11-29" {
  item      = "aws-sdk-go-v2/appmonetization/release-2026-11-29"
  as_of     = "2026-11-30T15:56:52Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51464"
  state     = "new_service"
  unmatched = true
}

case "decision-created-appstream-2026-05-01" {
  item      = "aws-sdk-go-v2/appstream/release-2026-05-01"
  as_of     = "2026-11-19T19:21:00Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-19: filed #51131"
  state     = "gap"
  unmatched = true
}

case "decision-created-appstream-2026-11-13" {
  item      = "aws-sdk-go-v2/appstream/release-2026-11-13"
  as_of     = "2026-11-19T19:21:00Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-19: filed #51132, #51131"
  state     = "gap"
  unmatched = true
}

case "decision-created-appstream-2026-11-19" {
  item      = "aws-sdk-go-v2/appstream/release-2026-11-19"
  as_of     = "2026-11-20T15:07:31Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51169"
  state     = "gap"
  unmatched = true
}

case "decision-created-assurance-2026-12-01-2" {
  item      = "aws-sdk-go-v2/assurance/release-2026-12-01.2"
  as_of     = "2026-12-02T13:54:37Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-02: filed #51534"
  state     = "new_service"
  unmatched = true
}

case "decision-created-autoscaling-2026-10-21" {
  item      = "aws-sdk-go-v2/autoscaling/release-2026-10-21"
  as_of     = "2026-11-13T20:49:00Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-13: filed #50996"
  state     = "gap"
  unmatched = true
}

case "decision-created-backup-2026-11-20" {
  item      = "aws-sdk-go-v2/backup/release-2026-11-20"
  as_of     = "2026-11-21T01:21:30Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-21: filed #51204"
  state     = "gap"
  unmatched = true
}

case "decision-created-backup-2026-11-29" {
  item      = "aws-sdk-go-v2/backup/release-2026-11-29"
  as_of     = "2026-11-30T15:53:52Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51417, #51418, #51419"
  state     = "gap"
  unmatched = true
}

case "decision-created-backupexternal-2026-11-29" {
  item      = "aws-sdk-go-v2/backupexternal/release-2026-11-29"
  as_of     = "2026-11-30T15:53:48Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51416, #51420, #51421, #51422, #51423"
  state     = "new_service"
  unmatched = true
}

case "decision-created-bedrock-2025-12-03" {
  item      = "aws-sdk-go-v2/bedrock/release-2025-12-03"
  as_of     = "2026-11-24T20:17:41Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51333"
  state     = "gap"
  unmatched = true
}

case "decision-created-bedrock-2026-10-20" {
  item      = "aws-sdk-go-v2/bedrock/release-2026-10-20"
  as_of     = "2026-11-16T18:08:24Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-16: filed #51034"
  state     = "gap"
  unmatched = true
}

case "decision-created-bedrock-2026-11-20" {
  item      = "aws-sdk-go-v2/bedrock/release-2026-11-20"
  as_of     = "2026-11-20T22:27:34Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51194, #51195, #51196, #51199"
  state     = "gap"
  unmatched = true
}

case "decision-created-bedrockagent-2026-12-01" {
  item      = "aws-sdk-go-v2/bedrockagent/release-2026-12-01"
  as_of     = "2026-12-01T13:51:33Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-01: filed #51482"
  state     = "gap"
  unmatched = true
}

case "decision-created-bedrockagentcorecontrol-2026-07-28" {
  item      = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-07-28"
  as_of     = "2026-11-24T18:42:02Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51317"
  state     = "gap"
  unmatched = true
}

case "decision-created-bedrockagentcorecontrol-2026-10-29" {
  item      = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-10-29"
  as_of     = "2026-11-20T16:19:14Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51171"
  state     = "gap"
  unmatched = true
}

case "decision-created-bedrockagentcorecontrol-2026-11-11" {
  item      = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-11-11"
  as_of     = "2026-11-20T14:52:41Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51157, #51158, #51159"
  state     = "gap"
  unmatched = true
}

case "decision-created-bedrockagentcorecontrol-2026-11-18" {
  item      = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-11-18"
  as_of     = "2026-08-07T15:34:46Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51164, #51165, #49352"
  state     = "gap"
  unmatched = true
}

case "decision-created-bedrockagentcorecontrol-2026-11-30" {
  item      = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-11-30"
  as_of     = "2026-11-30T15:54:20Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51424"
  state     = "gap"
  unmatched = true
}

case "decision-created-bedrockagentcorecontrol-2026-12-01-2" {
  item      = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-12-01.2"
  as_of     = "2026-12-02T13:53:36Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-02: filed #51519, #51520, #51521, #51522"
  state     = "gap"
  unmatched = true
}

case "decision-created-budgets-2026-12-01-2" {
  item      = "aws-sdk-go-v2/budgets/release-2026-12-01.2"
  as_of     = "2026-12-02T13:54:10Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-02: filed #51527, #51528"
  state     = "gap"
  unmatched = true
}

case "decision-created-cleanrooms-2026-10-20" {
  item      = "aws-sdk-go-v2/cleanrooms/release-2026-10-20"
  as_of     = "2026-11-16T18:12:50Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-16: filed #51037"
  state     = "gap"
  unmatched = true
}

case "decision-created-cloudextensions-2026-11-29" {
  item      = "aws-sdk-go-v2/cloudextensions/release-2026-11-29"
  as_of     = "2026-11-30T15:54:24Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51425, #51426, #51427"
  state     = "new_service"
  unmatched = true
}

case "decision-created-cloudformation-2026-11-19" {
  item      = "aws-sdk-go-v2/cloudformation/release-2026-11-19"
  as_of     = "2026-11-20T14:52:16Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51150"
  state     = "gap"
  unmatched = true
}

case "decision-created-cloudwatch-2026-11-27" {
  item      = "aws-sdk-go-v2/cloudwatch/release-2026-11-27"
  as_of     = "2026-11-30T15:54:38Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51428"
  state     = "gap"
  unmatched = true
}

case "decision-created-cloudwatchomni-2026-11-29" {
  item      = "aws-sdk-go-v2/cloudwatchomni/release-2026-11-29"
  as_of     = "2026-11-30T15:54:42Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51429, #51430, #51431, #51432, #51433"
  state     = "gap"
  unmatched = true
}

case "decision-created-codedeploy-2026-10-19" {
  item      = "aws-sdk-go-v2/codedeploy/release-2026-10-19"
  as_of     = "2026-11-16T18:11:24Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-16: filed #51035"
  state     = "gap"
  unmatched = true
}

case "decision-created-cognitoidentityprovider-2026-11-13" {
  item      = "aws-sdk-go-v2/cognitoidentityprovider/release-2026-11-13"
  as_of     = "2026-11-20T15:07:20Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51166"
  state     = "gap"
  unmatched = true
}

case "decision-created-cognitoidentityprovider-2026-11-19" {
  item      = "aws-sdk-go-v2/cognitoidentityprovider/release-2026-11-19"
  as_of     = "2026-11-20T15:07:24Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51167, #51168"
  state     = "gap"
  unmatched = true
}

case "decision-created-connecthealth-2026-03-05" {
  item      = "aws-sdk-go-v2/connecthealth/release-2026-03-05"
  as_of     = "2026-11-24T20:17:56Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51337"
  state     = "new_service"
  unmatched = true
}

case "decision-created-context-2026-12-01-2" {
  item      = "aws-sdk-go-v2/context/release-2026-12-01.2"
  as_of     = "2026-12-02T13:54:40Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-02: filed #51535"
  state     = "new_service"
  unmatched = true
}

case "decision-created-continuum-2026-12-01-2" {
  item      = "aws-sdk-go-v2/continuum/release-2026-12-01.2"
  as_of     = "2026-12-02T13:54:25Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-02: filed #51531, #51532, #51533"
  state     = "gap"
  unmatched = true
}

case "decision-created-credentialbroker-2026-11-29" {
  item      = "aws-sdk-go-v2/credentialbroker/release-2026-11-29"
  as_of     = "2026-11-30T15:55:13Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51437, #51438"
  state     = "new_service"
  unmatched = true
}

case "decision-created-credentialbrokercontrol-2026-11-29" {
  item      = "aws-sdk-go-v2/credentialbrokercontrol/release-2026-11-29"
  as_of     = "2026-11-30T15:55:02Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51434, #51435, #51436"
  state     = "new_service"
  unmatched = true
}

case "decision-created-customerprofiles-2026-11-30" {
  item      = "aws-sdk-go-v2/customerprofiles/release-2026-11-30"
  as_of     = "2026-11-30T15:55:24Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51440"
  state     = "gap"
  unmatched = true
}

case "decision-created-dlm-2026-12-01" {
  item      = "aws-sdk-go-v2/dlm/release-2026-12-01"
  as_of     = "2026-12-01T13:51:29Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-01: filed #51481"
  state     = "gap"
  unmatched = true
}

case "decision-created-dynamodb-2026-09-30" {
  item      = "aws-sdk-go-v2/dynamodb/release-2026-09-30"
  as_of     = "2026-11-20T16:19:17Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51172"
  state     = "gap"
  unmatched = true
}

case "decision-created-ec2-2025-11-21" {
  item      = "aws-sdk-go-v2/ec2/release-2025-11-21"
  as_of     = "2026-11-24T20:52:39Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51346"
  state     = "gap"
  unmatched = true
}

case "decision-created-ec2-2026-09-28" {
  item      = "aws-sdk-go-v2/ec2/release-2026-09-28"
  as_of     = "2026-11-19T19:21:06Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-19: filed #51133, #51134"
  state     = "gap"
  unmatched = true
}

case "decision-created-ec2-2026-11-12" {
  item      = "aws-sdk-go-v2/ec2/release-2026-11-12"
  as_of     = "2026-11-19T19:21:13Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-19: filed #51135, #51136, #51137"
  state     = "gap"
  unmatched = true
}

case "decision-created-ec2-2026-11-13" {
  item      = "aws-sdk-go-v2/ec2/release-2026-11-13"
  as_of     = "2026-11-18T17:25:40Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-18: filed #51099, #51100"
  state     = "gap"
  unmatched = true
}

case "decision-created-ec2-2026-11-20" {
  item      = "aws-sdk-go-v2/ec2/release-2026-11-20"
  as_of     = "2026-11-20T22:27:54Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51200"
  state     = "gap"
  unmatched = true
}

case "decision-created-ec2-2026-11-29" {
  item      = "aws-sdk-go-v2/ec2/release-2026-11-29"
  as_of     = "2026-11-30T15:55:40Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51444"
  state     = "gap"
  unmatched = true
}

case "decision-created-ec2-2026-12-01" {
  item      = "aws-sdk-go-v2/ec2/release-2026-12-01"
  as_of     = "2026-12-01T13:51:06Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-01: filed #51476, #51477, #51478, #51479, #51480"
  state     = "gap"
  unmatched = true
}

case "decision-created-ecr-2026-11-30" {
  item      = "aws-sdk-go-v2/ecr/release-2026-11-30"
  as_of     = "2026-11-30T15:55:44Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51445"
  state     = "gap"
  unmatched = true
}

case "decision-created-ecrpublic-2026-11-30" {
  item      = "aws-sdk-go-v2/ecrpublic/release-2026-11-30"
  as_of     = "2026-11-30T15:55:47Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51446"
  state     = "gap"
  unmatched = true
}

case "decision-duplicate-ecs-2026-10-19" {
  item      = "aws-sdk-go-v2/ecs/release-2026-10-19"
  as_of     = "2026-11-16T14:42:57Z"
  code      = true
  kind      = "decision-duplicate"
  note      = "decided created (#51027) on 2026-11-16, but #50935 and PR #50957 already covered it"
  state     = "covered"
  same      = [50957, 51027]
  expect {
    number   = 50935
    category = "already_tracked"
  }
}

case "decision-created-eks-2026-08-19" {
  item      = "aws-sdk-go-v2/eks/release-2026-08-19"
  as_of     = "2026-11-24T18:41:52Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51314, #51315"
  state     = "gap"
  unmatched = true
}

case "decision-created-eks-2026-12-01-2" {
  item      = "aws-sdk-go-v2/eks/release-2026-12-01.2"
  as_of     = "2026-12-02T13:53:32Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-02: filed #51518"
  state     = "gap"
  unmatched = true
}

case "decision-created-elasticloadbalancingv2-2026-11-19" {
  item      = "aws-sdk-go-v2/elasticloadbalancingv2/release-2026-11-19"
  as_of     = "2026-11-20T14:52:20Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51151"
  state     = "gap"
  unmatched = true
}

case "decision-created-elbproxy-2026-11-25" {
  item      = "aws-sdk-go-v2/elbproxy/release-2026-11-25"
  as_of     = "2026-11-30T15:55:51Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51447, #51448, #51449"
  state     = "new_service"
  unmatched = true
}

case "decision-created-elementalinference-2026-05-27" {
  item      = "aws-sdk-go-v2/elementalinference/release-2026-05-27"
  as_of     = "2026-11-24T18:44:59Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51323"
  state     = "unimplemented"
  unmatched = true
}

case "decision-created-emr-2026-11-29" {
  item      = "aws-sdk-go-v2/emr/release-2026-11-29"
  as_of     = "2026-11-30T15:56:02Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51450"
  state     = "gap"
  unmatched = true
}

case "decision-created-fsx-2026-11-23" {
  item      = "aws-sdk-go-v2/fsx/release-2026-11-23"
  as_of     = "2026-11-23T23:26:56Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-23: filed #51279, #51280, #51281, #51282, #51283, #51284, #51285"
  state     = "gap"
  unmatched = true
}

case "decision-created-gamelift-2026-11-10" {
  item      = "aws-sdk-go-v2/gamelift/release-2026-11-10"
  as_of     = "2026-11-20T16:19:28Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51176"
  state     = "gap"
  unmatched = true
}

case "decision-created-glue-2025-12-01" {
  item      = "aws-sdk-go-v2/glue/release-2025-12-01"
  as_of     = "2026-11-24T20:36:49Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51342"
  state     = "gap"
  unmatched = true
}

case "decision-created-glue-2026-11-05" {
  item      = "aws-sdk-go-v2/glue/release-2026-11-05"
  as_of     = "2026-11-19T19:21:31Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-19: filed #51140"
  state     = "gap"
  unmatched = true
}

case "decision-created-glue-2026-11-29" {
  item      = "aws-sdk-go-v2/glue/release-2026-11-29"
  as_of     = "2026-11-30T15:55:20Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51439, #51451, #51452, #51453"
  state     = "gap"
  unmatched = true
}

case "decision-created-guardduty-2026-10-19" {
  item      = "aws-sdk-go-v2/guardduty/release-2026-10-19"
  as_of     = "2026-11-16T17:56:05Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-16: filed #51031"
  state     = "gap"
  unmatched = true
}

case "decision-created-iam-2026-08-12" {
  item      = "aws-sdk-go-v2/iam/release-2026-08-12"
  as_of     = "2026-11-24T18:44:52Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51321"
  state     = "gap"
  unmatched = true
}

case "decision-created-iam-2026-11-18" {
  item      = "aws-sdk-go-v2/iam/release-2026-11-18"
  as_of     = "2026-11-19T15:49:33Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-19: filed #51118, #51119"
  state     = "gap"
  unmatched = true
}

case "decision-created-iam-2026-11-19" {
  item      = "aws-sdk-go-v2/iam/release-2026-11-19"
  as_of     = "2026-11-24T14:46:36Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51296, #51297"
  state     = "gap"
  unmatched = true
}

case "decision-created-iam-2026-12-01-2" {
  item      = "aws-sdk-go-v2/iam/release-2026-12-01.2"
  as_of     = "2026-12-02T13:53:08Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-02: filed #51512, #51513, #51514, #51515, #51516"
  state     = "gap"
  unmatched = true
}

case "decision-created-inspector2-2026-11-20" {
  item      = "aws-sdk-go-v2/inspector2/release-2026-11-20"
  as_of     = "2026-11-30T15:56:16Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51454"
  state     = "gap"
  unmatched = true
}

case "decision-created-ivs-2026-04-22" {
  item      = "aws-sdk-go-v2/ivs/release-2026-04-22"
  as_of     = "2026-11-24T20:05:33Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51330, #51331"
  state     = "gap"
  unmatched = true
}

case "decision-created-kafka-2026-08-24" {
  item      = "aws-sdk-go-v2/kafka/release-2026-08-24"
  as_of     = "2026-11-20T16:19:22Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51174"
  state     = "gap"
  unmatched = true
}

case "decision-created-kafka-2026-11-19" {
  item      = "aws-sdk-go-v2/kafka/release-2026-11-19"
  as_of     = "2026-11-20T14:52:35Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51155"
  state     = "gap"
  unmatched = true
}

case "decision-created-keyspaces-2026-01-20" {
  item      = "aws-sdk-go-v2/keyspaces/release-2026-01-20"
  as_of     = "2026-11-24T20:36:40Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51339"
  state     = "gap"
  unmatched = true
}

case "decision-created-kinesisvideo-2025-11-21" {
  item      = "aws-sdk-go-v2/kinesisvideo/release-2025-11-21"
  as_of     = "2026-11-24T20:36:43Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51340"
  state     = "gap"
  unmatched = true
}

case "decision-created-lakeformation-2026-12-01" {
  item      = "aws-sdk-go-v2/lakeformation/release-2026-12-01"
  as_of     = "2026-12-01T13:51:38Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-01: filed #51483"
  state     = "gap"
  unmatched = true
}

case "decision-created-lambda-2026-11-13" {
  item      = "aws-sdk-go-v2/lambda/release-2026-11-13"
  as_of     = "2026-11-16T18:27:46Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-16: filed #51043"
  state     = "gap"
  unmatched = true
}

case "decision-created-lambdacore-2026-11-16" {
  item      = "aws-sdk-go-v2/lambdacore/release-2026-11-16"
  as_of     = "2026-11-18T17:18:32Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-18: filed #51097"
  state     = "gap"
  unmatched = true
}

case "decision-created-lambdamicrovms-2026-11-20" {
  item      = "aws-sdk-go-v2/lambdamicrovms/release-2026-11-20"
  as_of     = "2026-11-23T16:36:17Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-23: filed #51264, #51265"
  state     = "gap"
  unmatched = true
}

case "decision-created-mediaconnect-2026-10-26" {
  item      = "aws-sdk-go-v2/mediaconnect/release-2026-10-26"
  as_of     = "2026-11-17T15:08:28Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-17: filed #51060"
  state     = "gap"
  unmatched = true
}

case "decision-created-medialive-2026-02-24" {
  item      = "aws-sdk-go-v2/medialive/release-2026-02-24"
  as_of     = "2026-11-24T20:17:49Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51335"
  state     = "gap"
  unmatched = true
}

case "decision-created-medialive-2026-05-27" {
  item      = "aws-sdk-go-v2/medialive/release-2026-05-27"
  as_of     = "2026-11-24T18:42:13Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51320"
  state     = "gap"
  unmatched = true
}

case "decision-created-medialive-2026-11-20" {
  item      = "aws-sdk-go-v2/medialive/release-2026-11-20"
  as_of     = "2026-11-30T15:56:20Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51455"
  state     = "gap"
  unmatched = true
}

case "decision-created-mediatailor-2026-05-05" {
  item      = "aws-sdk-go-v2/mediatailor/release-2026-05-05"
  as_of     = "2026-11-24T20:05:41Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51332"
  state     = "unimplemented"
  unmatched = true
}

case "decision-created-neptunegraph-2026-11-27" {
  item      = "aws-sdk-go-v2/neptunegraph/release-2026-11-27"
  as_of     = "2026-11-30T15:56:24Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51456"
  state     = "gap"
  unmatched = true
}

case "decision-created-networkfirewall-2026-11-16" {
  item      = "aws-sdk-go-v2/networkfirewall/release-2026-11-16"
  as_of     = "2026-11-17T15:14:26Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-17: filed #51066"
  state     = "gap"
  unmatched = true
}

case "decision-created-networkflowmonitor-2026-11-16" {
  item      = "aws-sdk-go-v2/networkflowmonitor/release-2026-11-16"
  as_of     = "2026-11-18T17:06:22Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-18: filed #51093"
  state     = "gap"
  unmatched = true
}

case "decision-created-networkmanager-2026-11-29" {
  item      = "aws-sdk-go-v2/networkmanager/release-2026-11-29"
  as_of     = "2026-11-30T15:55:29Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51441, #51442, #51443"
  state     = "gap"
  unmatched = true
}

case "decision-created-networkmanager-2026-12-02" {
  item      = "aws-sdk-go-v2/networkmanager/release-2026-12-02"
  as_of     = "2026-12-02T18:55:09Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-02: filed #51544, #51545"
  state     = "gap"
  unmatched = true
}

case "decision-created-networksecuritymanager-2026-11-20" {
  item      = "aws-sdk-go-v2/networksecuritymanager/release-2026-11-20"
  as_of     = "2026-11-23T16:36:24Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-23: filed #51266, #51267"
  state     = "gap"
  unmatched = true
}

case "decision-created-novaact-2025-12-02" {
  item      = "aws-sdk-go-v2/novaact/release-2025-12-02"
  as_of     = "2026-11-24T20:36:53Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51343"
  state     = "new_service"
  unmatched = true
}

case "decision-created-observabilityadmin-2026-10-19" {
  item      = "aws-sdk-go-v2/observabilityadmin/release-2026-10-19"
  as_of     = "2026-11-16T18:14:08Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-16: filed #51038"
  state     = "gap"
  unmatched = true
}

case "decision-created-omics-2026-03-27" {
  item      = "aws-sdk-go-v2/omics/release-2026-03-27"
  as_of     = "2026-11-24T20:17:59Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51338"
  state     = "unimplemented"
  unmatched = true
}

case "decision-created-opensearch-2026-11-27" {
  item      = "aws-sdk-go-v2/opensearch/release-2026-11-27"
  as_of     = "2026-11-30T15:56:48Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51463"
  state     = "gap"
  unmatched = true
}

case "decision-created-opensearchmemory-2026-11-16" {
  item      = "aws-sdk-go-v2/opensearchmemory/release-2026-11-16"
  as_of     = "2026-11-17T14:56:43Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-17: filed #51056"
  state     = "new_service"
  unmatched = true
}

case "decision-created-opensearchserverless-2025-12-02" {
  item      = "aws-sdk-go-v2/opensearchserverless/release-2025-12-02"
  as_of     = "2026-11-24T20:36:46Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51341"
  state     = "gap"
  unmatched = true
}

case "decision-created-opensearchserverless-2026-10-22" {
  item      = "aws-sdk-go-v2/opensearchserverless/release-2026-10-22"
  as_of     = "2026-11-13T20:39:56Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-13: filed #50991"
  state     = "gap"
  unmatched = true
}

case "decision-created-payments-2026-11-20" {
  item      = "aws-sdk-go-v2/payments/release-2026-11-20"
  as_of     = "2026-11-20T22:27:48Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51198"
  state     = "new_service"
  unmatched = true
}

case "decision-created-polly-2026-11-19" {
  item      = "aws-sdk-go-v2/polly/release-2026-11-19"
  as_of     = "2026-11-20T14:52:32Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51154"
  state     = "gap"
  unmatched = true
}

case "decision-created-quicksight-2026-07-10" {
  item      = "aws-sdk-go-v2/quicksight/release-2026-07-10"
  as_of     = "2026-11-21T19:02:20Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-21: filed #51221"
  state     = "gap"
  unmatched = true
}

case "decision-created-quicksight-2026-10-01" {
  item      = "aws-sdk-go-v2/quicksight/release-2026-10-01"
  as_of     = "2026-11-20T16:19:34Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51178"
  state     = "gap"
  unmatched = true
}

case "decision-created-quicksight-2026-10-21" {
  item      = "aws-sdk-go-v2/quicksight/release-2026-10-21"
  as_of     = "2026-11-16T18:04:49Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-18: filed #51032, #51033"
  state     = "gap"
  unmatched = true
}

case "decision-created-quicksight-2026-11-21" {
  item      = "aws-sdk-go-v2/quicksight/release-2026-11-21"
  as_of     = "2026-11-21T19:02:23Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-21: filed #51222, #51223, #51224, #51225, #51226"
  state     = "gap"
  unmatched = true
}

case "decision-created-rds-2026-02-17" {
  item      = "aws-sdk-go-v2/rds/release-2026-02-17"
  as_of     = "2026-11-24T20:17:52Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51336"
  state     = "gap"
  unmatched = true
}

case "decision-created-rds-2026-10-20" {
  item      = "aws-sdk-go-v2/rds/release-2026-10-20"
  as_of     = "2026-11-13T20:31:05Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-13: filed #50989"
  state     = "gap"
  unmatched = true
}

case "decision-created-rds-2026-11-19" {
  item      = "aws-sdk-go-v2/rds/release-2026-11-19"
  as_of     = "2026-11-20T14:52:38Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51156"
  state     = "gap"
  unmatched = true
}

case "decision-created-rds-2026-12-02" {
  item      = "aws-sdk-go-v2/rds/release-2026-12-02"
  as_of     = "2026-12-02T18:54:41Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-02: filed #51539, #51540, #51541, #51542, #51543"
  state     = "gap"
  unmatched = true
}

case "decision-created-redshift-2026-11-29" {
  item      = "aws-sdk-go-v2/redshift/release-2026-11-29"
  as_of     = "2026-11-30T15:56:27Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51457"
  state     = "gap"
  unmatched = true
}

case "decision-created-redshiftserverless-2026-11-29" {
  item      = "aws-sdk-go-v2/redshiftserverless/release-2026-11-29"
  as_of     = "2026-11-30T15:56:31Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51458"
  state     = "gap"
  unmatched = true
}

case "decision-created-redshiftserverless-2026-12-01-2" {
  item      = "aws-sdk-go-v2/redshiftserverless/release-2026-12-01.2"
  as_of     = "2026-12-02T13:54:17Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-02: filed #51529, #51530"
  state     = "gap"
  unmatched = true
}

case "decision-created-rolesanywhere-2026-11-13" {
  item      = "aws-sdk-go-v2/rolesanywhere/release-2026-11-13"
  as_of     = "2026-11-24T14:46:50Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51299, #51300"
  state     = "gap"
  unmatched = true
}

case "decision-created-rolesanywhere-2026-11-19" {
  item      = "aws-sdk-go-v2/rolesanywhere/release-2026-11-19"
  as_of     = "2026-11-24T14:46:46Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51298"
  state     = "gap"
  unmatched = true
}

case "decision-created-route53-2026-11-19" {
  item      = "aws-sdk-go-v2/route53/release-2026-11-19"
  as_of     = "2026-11-20T14:52:23Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51152, #51153"
  state     = "gap"
  unmatched = true
}

case "decision-created-route53-2026-11-20" {
  item      = "aws-sdk-go-v2/route53/release-2026-11-20"
  as_of     = "2026-11-23T16:36:11Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-23: filed #51262, #51263"
  state     = "gap"
  unmatched = true
}

case "decision-created-s3-2026-11-18" {
  item      = "aws-sdk-go-v2/s3/release-2026-11-18"
  as_of     = "2026-11-19T15:49:54Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-19: filed #51121"
  state     = "gap"
  unmatched = true
}

case "decision-created-s3tables-2026-11-29" {
  item      = "aws-sdk-go-v2/s3tables/release-2026-11-29"
  as_of     = "2026-11-30T15:56:34Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51459"
  state     = "gap"
  unmatched = true
}

case "decision-created-s3vectors-2026-11-16" {
  item      = "aws-sdk-go-v2/s3vectors/release-2026-11-16"
  as_of     = "2026-11-18T17:09:41Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-18: filed #51094"
  state     = "gap"
  unmatched = true
}

case "decision-created-sagemaker-2026-08-10" {
  item      = "aws-sdk-go-v2/sagemaker/release-2026-08-10"
  as_of     = "2026-11-20T16:19:19Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51173"
  state     = "gap"
  unmatched = true
}

case "decision-created-sagemaker-2026-10-30" {
  item      = "aws-sdk-go-v2/sagemaker/release-2026-10-30"
  as_of     = "2026-11-19T19:21:23Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-19: filed #51138, #51139"
  state     = "gap"
  unmatched = true
}

case "decision-created-sagemaker-2026-11-09" {
  item      = "aws-sdk-go-v2/sagemaker/release-2026-11-09"
  as_of     = "2026-11-21T01:21:24Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-21: filed #51202"
  state     = "partial"
  different = [51143]
}

case "decision-created-sagemaker-2026-11-20" {
  item      = "aws-sdk-go-v2/sagemaker/release-2026-11-20"
  as_of     = "2026-11-20T22:27:28Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51192"
  state     = "gap"
  unmatched = true
}

case "decision-created-sagemaker-2026-11-30" {
  item      = "aws-sdk-go-v2/sagemaker/release-2026-11-30"
  as_of     = "2026-11-30T15:56:38Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51460, #51461"
  state     = "gap"
  unmatched = true
}

case "decision-created-sesv2-2026-07-20" {
  item      = "aws-sdk-go-v2/sesv2/release-2026-07-20"
  as_of     = "2026-11-24T18:42:06Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51318"
  state     = "gap"
  unmatched = true
}

case "decision-created-sesv2-2026-11-18" {
  item      = "aws-sdk-go-v2/sesv2/release-2026-11-18"
  as_of     = "2026-11-19T15:50:01Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-19: filed #51123"
  state     = "gap"
  unmatched = true
}

case "decision-created-signin-2026-06-10" {
  item      = "aws-sdk-go-v2/signin/release-2026-06-10"
  as_of     = "2026-11-24T18:44:55Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51322"
  state     = "unimplemented"
  unmatched = true
}

case "decision-created-signin-2026-11-09" {
  item      = "aws-sdk-go-v2/signin/release-2026-11-09"
  as_of     = "2026-11-20T22:18:19Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51191"
  state     = "unimplemented"
  unmatched = true
}

case "decision-created-ssm-2026-07-07" {
  item      = "aws-sdk-go-v2/ssm/release-2026-07-07"
  as_of     = "2026-11-24T18:42:09Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51319"
  state     = "gap"
  unmatched = true
}

case "decision-created-sts-2026-11-19" {
  item      = "aws-sdk-go-v2/sts/release-2026-11-19"
  as_of     = "2026-11-21T01:21:27Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-21: filed #51203"
  state     = "gap"
  unmatched = true
}

case "decision-created-sts-2026-12-01-2" {
  item      = "aws-sdk-go-v2/sts/release-2026-12-01.2"
  as_of     = "2026-12-02T13:53:28Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-12-02: filed #51517"
  state     = "gap"
  unmatched = true
}

case "decision-created-textract-2026-11-20" {
  item      = "aws-sdk-go-v2/textract/release-2026-11-20"
  as_of     = "2026-11-20T22:18:08Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-20: filed #51188, #51189, #51190"
  state     = "unimplemented"
  unmatched = true
}

case "decision-created-wafv2-2026-11-18" {
  item      = "aws-sdk-go-v2/wafv2/release-2026-11-18"
  as_of     = "2026-11-19T15:50:05Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-19: filed #51124"
  state     = "gap"
  unmatched = true
}

case "decision-created-wellarchitected-2026-11-16" {
  item      = "aws-sdk-go-v2/wellarchitected/release-2026-11-16"
  as_of     = "2026-11-17T15:00:04Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-17: filed #51057"
  state     = "gap"
  unmatched = true
}

case "decision-created-workspaces-2026-08-18" {
  item      = "aws-sdk-go-v2/workspaces/release-2026-08-18"
  as_of     = "2026-11-24T18:41:49Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-24: filed #51313"
  state     = "gap"
  unmatched = true
}

case "decision-created-workspaces-2026-11-16" {
  item      = "aws-sdk-go-v2/workspaces/release-2026-11-16"
  as_of     = "2026-11-18T17:17:26Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-18: filed #51096"
  state     = "gap"
  unmatched = true
}

case "decision-created-workspaces-2026-11-29" {
  item      = "aws-sdk-go-v2/workspaces/release-2026-11-29"
  as_of     = "2026-11-30T15:56:45Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-30: filed #51462"
  state     = "gap"
  unmatched = true
}

case "decision-created-xray-2026-10-19" {
  item      = "aws-sdk-go-v2/xray/release-2026-10-19"
  as_of     = "2026-11-16T18:24:41Z"
  code      = true
  kind      = "decision-created"
  note      = "harvested from the created decision of 2026-11-16: filed #51039"
  state     = "gap"
  unmatched = true
}

case "decision-duplicate-appstream-2026-11-17" {
  item      = "aws-sdk-go-v2/appstream/release-2026-11-17"
  as_of     = "2026-11-30T15:58:22Z"
  code      = true
  kind      = "decision-duplicate"
  note      = "harvested from the duplicate decision of 2026-11-30: #51179"
  state     = "covered"
  expect {
    number   = 51179
    category = "already_tracked"
  }
}

case "decision-duplicate-bedrockagentcorecontrol-2026-11-19" {
  item      = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-11-19"
  as_of     = "2026-11-20T15:08:47Z"
  code      = true
  kind      = "decision-duplicate"
  note      = "harvested from the duplicate decision of 2026-11-20: #49352"
  state     = "covered"
  expect {
    number   = 49352
    category = "already_tracked"
  }
}

case "decision-duplicate-cloudfront-2026-11-19" {
  item      = "aws-sdk-go-v2/cloudfront/release-2026-11-19"
  as_of     = "2026-11-20T15:08:49Z"
  code      = true
  kind      = "decision-duplicate"
  note      = "harvested from the duplicate decision of 2026-11-20: #51160, #51161, #51162, #51163"
  state     = "covered"
  same      = [51161, 51162, 51163]
  expect {
    number   = 51160
    category = "already_tracked"
  }
}

case "decision-duplicate-cloudfront-2026-11-20" {
  item      = "aws-sdk-go-v2/cloudfront/release-2026-11-20"
  as_of     = "2026-11-23T16:34:21Z"
  code      = true
  kind      = "decision-duplicate"
  note      = "harvested from the duplicate decision of 2026-11-23: #51218, #51219"
  state     = "covered"
  same      = [51219]
  expect {
    number   = 51218
    category = "already_tracked"
  }
}

case "decision-duplicate-devopsagent-2026-12-02" {
  item      = "aws-sdk-go-v2/devopsagent/release-2026-12-02"
  as_of     = "2026-12-02T18:56:17Z"
  code      = true
  kind      = "decision-duplicate"
  note      = "harvested from the duplicate decision of 2026-12-02: #50711"
  state     = "covered"
  expect {
    number   = 50711
    category = "already_tracked"
  }
}

case "decision-duplicate-ecs-2026-11-16" {
  item      = "aws-sdk-go-v2/ecs/release-2026-11-16"
  as_of     = "2026-11-18T19:04:04Z"
  code      = true
  kind      = "decision-duplicate"
  note      = "harvested from the duplicate decision of 2026-11-18: #50573"
  state     = "covered"
  expect {
    number   = 50573
    category = "already_tracked"
  }
}

case "decision-duplicate-networkfirewall-2026-11-13" {
  item      = "aws-sdk-go-v2/networkfirewall/release-2026-11-13"
  as_of     = "2026-11-18T19:04:03Z"
  code      = true
  kind      = "decision-duplicate"
  note      = "harvested from the duplicate decision of 2026-11-18: #49288, #51098"
  state     = "covered"
  same      = [51098]
  expect {
    number   = 49288
    category = "already_tracked"
  }
}

case "decision-duplicate-secretsmanager-2026-11-12" {
  item      = "aws-sdk-go-v2/secretsmanager/release-2026-11-12"
  as_of     = "2026-11-18T19:04:01Z"
  code      = true
  kind      = "decision-duplicate"
  note      = "harvested from the duplicate decision of 2026-11-18: #51020"
  state     = "covered"
  expect {
    number   = 51020
    category = "already_tracked"
  }
}

case "decision-duplicate-wafv2-2026-11-20" {
  item      = "aws-sdk-go-v2/wafv2/release-2026-11-20"
  as_of     = "2026-11-23T23:28:53Z"
  code      = true
  kind      = "decision-duplicate"
  note      = "harvested from the duplicate decision of 2026-11-23: #51211"
  state     = "covered"
  same      = [51210, 51216]
  expect {
    number   = 51211
    category = "already_tracked"
  }
}

case "decision-post-covered-accelerate-data-lake-operations-with-apa" {
  post      = "https://aws.amazon.com/blogs/big-data/accelerate-data-lake-operations-with-apache-iceberg-v3-deletion-vectors-and-row-lineage/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #46948"
  state     = "covered"
  work      = true
  expect {
    number   = 46948
    category = "already_tracked"
  }
}

case "decision-post-covered-adaptive-infrastructure-for-foundation-m" {
  post      = "https://aws.amazon.com/blogs/machine-learning/adaptive-infrastructure-for-foundation-model-training-with-elastic-training-on-sagemaker-hyperpod/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #51143"
  state     = "covered"
  work      = true
  expect {
    number   = 51143
    category = "already_tracked"
  }
}

case "decision-post-covered-agents-that-transact-introducing-amazon" {
  post      = "https://aws.amazon.com/blogs/machine-learning/agents-that-transact-introducing-amazon-bedrock-agentcore-payments-built-with-coinbase-and-stripe/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48732, #48735"
  state     = "covered"
  work      = true
  same      = [48735]
  expect {
    number   = 48732
    category = "already_tracked"
  }
}

case "decision-post-covered-amazon-bedrock-agentcore-payments-is-now" {
  post      = "https://aws.amazon.com/blogs/machine-learning/amazon-bedrock-agentcore-payments-is-now-generally-available-enabling-agents-to-transact-safely-and-autonomously-at-scale/"
  as_of     = "2026-11-24T18:38:04Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48732, #48735"
  state     = "covered"
  work      = true
  same      = [48735]
  expect {
    number   = 48732
    category = "already_tracked"
  }
}

case "decision-post-covered-amazon-bedrock-guardrails-supports-cross" {
  post      = "https://aws.amazon.com/blogs/aws/amazon-bedrock-guardrails-supports-cross-account-safeguards-with-centralized-control-and-management/"
  as_of     = "2026-11-24T19:58:38Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48697"
  state     = "covered"
  work      = true
  expect {
    number   = 48697
    category = "already_implemented"
  }
}

case "decision-post-covered-amazon-cloudfront-flat-rate-pricing-plan" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/amazon-cloudfront-flat-rate-pricing-plans-new-features-and-expanded-capabilities/"
  as_of     = "2026-11-24T20:13:44Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #49232"
  state     = "covered"
  work      = true
  expect {
    number   = 49232
    category = "previously_considered"
  }
}

case "decision-post-covered-amazon-opensearch-serverless-introduces" {
  post      = "https://aws.amazon.com/blogs/big-data/amazon-opensearch-serverless-introduces-collection-groups-to-optimize-cost-for-multi-tenant-workloads/"
  as_of     = "2026-11-24T20:13:44Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #46308"
  state     = "covered"
  work      = true
  expect {
    number   = 46308
    category = "already_implemented"
  }
}

case "decision-post-covered-amazon-workspaces-launches-graphics-g6-g" {
  post      = "https://aws.amazon.com/blogs/desktop-and-application-streaming/amazon-workspaces-launches-graphics-g6-gr6-and-g6f-bundles/"
  as_of     = "2026-11-24T20:13:44Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48500"
  state     = "covered"
  work      = true
  expect {
    number   = 48500
    category = "previously_considered"
  }
}

case "decision-post-covered-announcing-aws-cloudtrail-event-aggregat" {
  post      = "https://aws.amazon.com/blogs/mt/announcing-aws-cloudtrail-event-aggregation-and-insights-for-data-events/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #50339, #50486"
  state     = "covered"
  work      = true
  same      = [50486]
  expect {
    number   = 50339
    category = "already_tracked"
  }
}

case "decision-post-covered-announcing-aws-well-architected-agent-an" {
  post      = "https://aws.amazon.com/blogs/aws/announcing-aws-well-architected-agent-an-ai-powered-intelligence-to-optimize-your-cloud-environment-preview/"
  as_of     = "2026-11-20T15:35:02Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-20: #51057"
  state     = "covered"
  work      = true
  expect {
    number   = 51057
    category = "already_tracked"
  }
}

case "decision-post-covered-announcing-general-availability-of-aws-d" {
  post      = "https://aws.amazon.com/blogs/mt/announcing-general-availability-of-aws-devops-agent/"
  as_of     = "2026-11-24T20:13:44Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #47795"
  state     = "covered"
  work      = true
  expect {
    number   = 47795
    category = "already_implemented"
  }
}

case "decision-post-covered-announcing-lambda-microvms-serverless-co" {
  post      = "https://aws.amazon.com/blogs/compute/announcing-lambda-microvms-serverless-compute-environments-with-vm-level-isolation-and-near-instant-startup/"
  as_of     = "2026-11-24T18:38:04Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48526, #48897"
  state     = "covered"
  work      = true
  same      = [48897]
  expect {
    number   = 48526
    category = "previously_considered"
  }
}

case "decision-post-covered-announcing-spark-connect-on-amazon-emr-s" {
  post      = "https://aws.amazon.com/blogs/big-data/announcing-spark-connect-on-amazon-emr-serverless-interactive-pyspark-development-anywhere/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48141"
  state     = "covered"
  work      = true
  expect {
    number   = 48141
    category = "already_tracked"
  }
}

case "decision-post-covered-apply-fine-grained-access-control-with-b" {
  post      = "https://aws.amazon.com/blogs/machine-learning/apply-fine-grained-access-control-with-bedrock-agentcore-gateway-interceptors/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #45331"
  state     = "covered"
  work      = true
  expect {
    number   = 45331
    category = "previously_considered"
  }
}

case "decision-post-covered-arc-zonal-shift-support-for-eks-auto-mod" {
  post      = "https://aws.amazon.com/blogs/containers/arc-zonal-shift-support-for-eks-auto-mode-and-karpenter/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #39946"
  state     = "covered"
  work      = true
  expect {
    number   = 39946
    category = "already_implemented"
  }
}

case "decision-post-covered-automate-prefix-lists-with-amazon-vpc-ip" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/automate-prefix-lists-with-amazon-vpc-ip-address-manager-ipam/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #44928"
  state     = "covered"
  work      = true
  expect {
    number   = 44928
    category = "already_tracked"
  }
}

case "decision-post-covered-aws-continuum-end-to-end-security-ai-age" {
  post      = "https://www.aboutamazon.com/news/aws/aws-continuum-end-to-end-security-ai-agents"
  as_of     = "2026-12-03T17:06:08Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-12-03: #51531, #51532, #51533"
  state     = "covered"
  work      = true
  same      = [51532, 51533]
  expect {
    number   = 51531
    category = "already_tracked"
  }
}

case "decision-post-covered-aws-continuum-for-code-vulnerabilities-i" {
  post      = "https://aws.amazon.com/blogs/aws/aws-continuum-for-code-vulnerabilities-is-now-generally-available/"
  as_of     = "2026-11-20T15:34:14Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-20: #50950, #50966"
  state     = "covered"
  work      = true
  same      = [50966]
  expect {
    number   = 50950
    category = "already_tracked"
  }
}

case "decision-post-covered-aws-devops-agent-helps-you-accelerate-in" {
  post      = "https://aws.amazon.com/blogs/aws/aws-devops-agent-helps-you-accelerate-incident-response-and-improve-system-reliability-preview/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #47795"
  state     = "covered"
  work      = true
  expect {
    number   = 47795
    category = "already_implemented"
  }
}

case "decision-post-covered-aws-glue-6-0-now-available-with-30-lower" {
  post      = "https://aws.amazon.com/blogs/aws/aws-glue-6-0-now-available-with-30-lower-price-and-full-apache-iceberg-v3-support/"
  as_of     = "2026-11-24T18:38:04Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #46948"
  state     = "covered"
  work      = true
  expect {
    number   = 46948
    category = "already_tracked"
  }
}

case "decision-post-covered-aws-launches-frontier-agents-for-securit" {
  post      = "https://aws.amazon.com/blogs/machine-learning/aws-launches-frontier-agents-for-security-testing-and-cloud-operations/"
  as_of     = "2026-11-24T20:13:44Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48774"
  state     = "covered"
  work      = true
  expect {
    number   = 48774
    category = "already_tracked"
  }
}

case "decision-post-covered-aws-network-firewall-proxy-and-native-na" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/aws-network-firewall-proxy-and-native-nat-gateway-integration/"
  as_of     = "2026-11-20T14:54:04Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-20: #49288"
  state     = "covered"
  work      = true
  expect {
    number   = 49288
    category = "already_tracked"
  }
}

case "decision-post-covered-aws-ops-agent-evolution-of-aws-devops-ag" {
  post      = "https://aws.amazon.com/blogs/mt/aws-ops-agent-evolution-of-aws-devops-agent/"
  as_of     = "2026-12-02T18:56:17Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-12-02: #50711, #51544"
  state     = "covered"
  work      = true
  same      = [51544]
  expect {
    number   = 50711
    category = "already_tracked"
  }
}

case "decision-post-covered-aws-security-agent-full-repository-code" {
  post      = "https://aws.amazon.com/blogs/security/aws-security-agent-full-repository-code-scanning-feature-now-available-in-preview/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48774"
  state     = "covered"
  work      = true
  expect {
    number   = 48774
    category = "already_tracked"
  }
}

case "decision-post-covered-aws-security-agent-on-demand-penetration" {
  post      = "https://aws.amazon.com/blogs/security/aws-security-agent-on-demand-penetration-testing-now-generally-available/"
  as_of     = "2026-11-24T20:13:44Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48774"
  state     = "covered"
  work      = true
  expect {
    number   = 48774
    category = "already_tracked"
  }
}

case "decision-post-covered-aws-security-hub-is-expanding-to-unify-s" {
  post      = "https://aws.amazon.com/blogs/security/aws-security-hub-is-expanding-to-unify-security-operations-across-multicloud-environments/"
  as_of     = "2026-11-24T20:13:44Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #49568"
  state     = "covered"
  work      = true
  expect {
    number   = 49568
    category = "previously_considered"
  }
}

case "decision-post-covered-aws-shield-advanced-is-embracing-the-aws" {
  post      = "https://aws.amazon.com/blogs/security/aws-shield-advanced-is-embracing-the-aws-waf-anti-ddos-managed-rule-group-what-changes-and-how-to-prepare/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #43149"
  state     = "covered"
  work      = true
  expect {
    number   = 43149
    category = "already_implemented"
  }
}

case "decision-post-covered-best-practices-for-creating-and-reorgani" {
  post      = "https://aws.amazon.com/blogs/database/best-practices-for-creating-and-reorganizing-data-with-additional-storage-volumes-in-amazon-rds-for-oracle/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #46093"
  state     = "covered"
  work      = true
  expect {
    number   = 46093
    category = "already_tracked"
  }
}

case "decision-post-covered-build-enterprise-search-for-agents-with" {
  post      = "https://aws.amazon.com/blogs/machine-learning/build-enterprise-search-for-agents-with-amazon-bedrock-managed-knowledge-base/"
  as_of     = "2026-11-24T18:38:04Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48744"
  state     = "covered"
  work      = true
  expect {
    number   = 48744
    category = "previously_considered"
  }
}

case "decision-post-covered-build-openclaw-agents-that-transact-with" {
  post      = "https://aws.amazon.com/blogs/machine-learning/build-openclaw-agents-that-transact-with-amazon-bedrock-agentcore-payments/"
  as_of     = "2026-11-24T18:38:04Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48732, #48735"
  state     = "covered"
  work      = true
  same      = [48735]
  expect {
    number   = 48732
    category = "already_tracked"
  }
}

case "decision-post-covered-build-reliable-ai-agents-with-amazon-bed" {
  post      = "https://aws.amazon.com/blogs/machine-learning/build-reliable-ai-agents-with-amazon-bedrock-agentcore-evaluations/"
  as_of     = "2026-11-24T20:13:44Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #47964"
  state     = "covered"
  work      = true
  expect {
    number   = 47964
    category = "already_implemented"
  }
}

case "decision-post-covered-build-resilient-and-scalable-multicloud" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/build-resilient-and-scalable-multicloud-connectivity-architectures-with-aws-interconnect-multicloud/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #47458"
  state     = "covered"
  work      = true
  expect {
    number   = 47458
    category = "already_tracked"
  }
}

case "decision-post-covered-building-fault-tolerant-long-running-app" {
  post      = "https://aws.amazon.com/blogs/compute/building-fault-tolerant-long-running-application-with-aws-lambda-durable-functions/"
  as_of     = "2026-11-24T20:13:44Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #45354"
  state     = "covered"
  work      = true
  expect {
    number   = 45354
    category = "previously_considered"
  }
}

case "decision-post-covered-building-highly-available-real-time-bidd" {
  post      = "https://aws.amazon.com/blogs/industries/building-highly-available-real-time-bidding-workloads-with-aws-rtb-fabric/"
  as_of     = "2026-11-20T22:19:35Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-20: #50243"
  state     = "covered"
  work      = true
  expect {
    number   = 50243
    category = "already_tracked"
  }
}

case "decision-post-covered-checkpointless-training-on-amazon-sagema" {
  post      = "https://aws.amazon.com/blogs/machine-learning/checkpointless-training-on-amazon-sagemaker-hyperpod-production-scale-training-with-faster-fault-recovery/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #51143"
  state     = "covered"
  work      = true
  expect {
    number   = 51143
    category = "already_tracked"
  }
}

case "decision-post-covered-configure-additional-storage-volumes-wit" {
  post      = "https://aws.amazon.com/blogs/database/configure-additional-storage-volumes-with-amazon-rds-for-sql-server/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #46093"
  state     = "covered"
  work      = true
  expect {
    number   = 46093
    category = "already_tracked"
  }
}

case "decision-post-covered-configuring-amazon-bedrock-agentcore-gat" {
  post      = "https://aws.amazon.com/blogs/machine-learning/configuring-amazon-bedrock-agentcore-gateway-for-secure-access-to-private-resources/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #47885"
  state     = "covered"
  work      = true
  expect {
    number   = 47885
    category = "already_implemented"
  }
}

case "decision-post-covered-create-a-sql-server-developer-edition-in" {
  post      = "https://aws.amazon.com/blogs/database/create-a-sql-server-developer-edition-instance-on-amazon-rds-for-sql-server/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48667, #46078"
  state     = "covered"
  work      = true
  same      = [46078]
  expect {
    number   = 48667
    category = "already_tracked"
  }
}

case "decision-post-covered-customize-ai-agent-browsing-with-proxies" {
  post      = "https://aws.amazon.com/blogs/machine-learning/customize-ai-agent-browsing-with-proxies-profiles-and-extensions-in-amazon-bedrock-agentcore-browser/"
  as_of     = "2026-11-24T20:13:44Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #46862"
  state     = "covered"
  work      = true
  expect {
    number   = 46862
    category = "already_implemented"
  }
}

case "decision-post-covered-deploying-vcf-9-1-on-amazon-evs-with-end" {
  post      = "https://aws.amazon.com/blogs/migration-and-modernization/deploying-vcf-9-1-on-amazon-evs-with-end-to-end-automation/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #43732"
  state     = "covered"
  work      = true
  expect {
    number   = 43732
    category = "already_tracked"
  }
}

case "decision-post-covered-dissolving-the-boundary-between-cloud-an" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/dissolving-the-boundary-between-cloud-and-network/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #47458"
  state     = "covered"
  work      = true
  expect {
    number   = 47458
    category = "already_tracked"
  }
}

case "decision-post-covered-distribute-ndi-content-from-aws-with-aws" {
  post      = "https://aws.amazon.com/blogs/media/distribute-ndi-content-from-aws-with-aws-elemental-mediaconnect/"
  as_of     = "2026-11-24T20:00:54Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #46945"
  state     = "covered"
  work      = true
  expect {
    number   = 46945
    category = "already_tracked"
  }
}

case "decision-post-covered-enable-ai-agents-to-pay-for-aws-marketpl" {
  post      = "https://aws.amazon.com/blogs/machine-learning/enable-ai-agents-to-pay-for-aws-marketplace-x402-products-with-amazon-bedrock-agentcore-payments/"
  as_of     = "2026-11-20T16:08:15Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-20: #48732, #48735, #48737"
  state     = "covered"
  work      = true
  same      = [48735, 48737]
  expect {
    number   = 48732
    category = "already_tracked"
  }
}

case "decision-post-covered-extending-mcp-support-for-amazon-bedrock" {
  post      = "https://aws.amazon.com/blogs/machine-learning/extending-mcp-support-for-amazon-bedrock-agentcore-gateway-2/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48179"
  state     = "covered"
  work      = true
  expect {
    number   = 48179
    category = "already_implemented"
  }
}

case "decision-post-covered-getting-started-with-change-data-capture" {
  post      = "https://aws.amazon.com/blogs/database/getting-started-with-change-data-capture-in-amazon-aurora-dsql/"
  as_of     = "2026-11-24T19:58:38Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #50813"
  state     = "covered"
  work      = true
  expect {
    number   = 50813
    category = "already_implemented"
  }
}

case "decision-post-covered-hyperpod-now-supports-multi-instance-gpu" {
  post      = "https://aws.amazon.com/blogs/machine-learning/hyperpod-now-supports-multi-instance-gpu-to-maximize-gpu-utilization-for-generative-ai-tasks/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #51143"
  state     = "covered"
  work      = true
  expect {
    number   = 51143
    category = "already_tracked"
  }
}

case "decision-post-covered-implementing-customer-managed-keys-for-a" {
  post      = "https://aws.amazon.com/blogs/compute/implementing-customer-managed-keys-for-aws-lambda-durable-functions-with-terraform/"
  as_of     = "2026-12-03T17:06:08Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-12-03: #50661"
  state     = "covered"
  work      = true
  expect {
    number   = 50661
    category = "already_implemented"
  }
}

case "decision-post-covered-introducing-amazon-sagemaker-hyperpod-gl" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-amazon-sagemaker-hyperpod-global-inference-gateway-one-endpoint-across-regions-and-clusters/"
  as_of     = "2026-11-21T01:22:47Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-21: #51192"
  state     = "covered"
  work      = true
  expect {
    number   = 51192
    category = "already_tracked"
  }
}

case "decision-post-covered-introducing-api-and-ai-security-on-aws-f" {
  post      = "https://aws.amazon.com/blogs/security/introducing-api-and-ai-security-on-aws-from-discovery-to-protection/"
  as_of     = "2026-11-23T23:28:53Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-23: #51197, #51211"
  state     = "covered"
  work      = true
  same      = [51211]
  expect {
    number   = 51197
    category = "already_tracked"
  }
}

case "decision-post-covered-introducing-aws-continuum-security-at-ma" {
  post      = "https://aws.amazon.com/blogs/security/introducing-aws-continuum-security-at-machine-speed/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #50950, #50966"
  state     = "covered"
  work      = true
  same      = [50966]
  expect {
    number   = 50950
    category = "already_implemented"
  }
}

case "decision-post-covered-introducing-aws-network-firewall-next-ge" {
  post      = "https://aws.amazon.com/blogs/security/introducing-aws-network-firewall-next-generation-policy/"
  as_of     = "2026-11-30T15:58:27Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-30: #51206"
  state     = "covered"
  work      = true
  same      = [50901, 50990]
  expect {
    number   = 51206
    category = "already_tracked"
  }
}

case "decision-post-covered-introducing-context-aware-rules-for-aws" {
  post      = "https://aws.amazon.com/blogs/security/introducing-context-aware-rules-for-aws-network-firewall/"
  as_of     = "2026-11-30T15:58:27Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-30: #51066"
  state     = "covered"
  work      = true
  expect {
    number   = 51066
    category = "already_tracked"
  }
}

case "decision-post-covered-introducing-granular-cost-attribution-fo" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-granular-cost-attribution-for-amazon-bedrock/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48691"
  state     = "covered"
  work      = true
  expect {
    number   = 48691
    category = "already_tracked"
  }
}

case "decision-post-covered-introducing-opentelemetry-promql-support" {
  post      = "https://aws.amazon.com/blogs/mt/introducing-opentelemetry-promql-support-in-amazon-cloudwatch/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #47449"
  state     = "covered"
  work      = true
  expect {
    number   = 47449
    category = "already_implemented"
  }
}

case "decision-post-covered-introducing-policy-based-routing-for-aws" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/introducing-policy-based-routing-for-aws-transit-gateway/"
  as_of     = "2026-11-20T22:19:35Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-20: #49256"
  state     = "covered"
  work      = true
  expect {
    number   = 49256
    category = "already_implemented"
  }
}

case "decision-post-covered-introducing-stateful-mcp-client-capabili" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-stateful-mcp-client-capabilities-on-amazon-bedrock-agentcore-runtime/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48703"
  state     = "covered"
  work      = true
  expect {
    number   = 48703
    category = "already_implemented"
  }
}

case "decision-post-covered-introducing-the-amazon-bedrock-trusted-a" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-the-amazon-bedrock-trusted-access-api-with-anthropics-enterprise-frontier-safeguards-and-enterprise-data-controls/"
  as_of     = "2026-11-24T14:47:56Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #51199"
  state     = "covered"
  work      = true
  expect {
    number   = 51199
    category = "already_tracked"
  }
}

case "decision-post-covered-introducing-the-new-aws-waf-security-ana" {
  post      = "https://aws.amazon.com/blogs/security/introducing-the-new-aws-waf-security-analytics-dashboard/"
  as_of     = "2026-11-20T14:54:04Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-20: #51124"
  state     = "covered"
  work      = true
  expect {
    number   = 51124
    category = "already_tracked"
  }
}

case "decision-post-covered-isolate-email-suppression-per-tenant-wit" {
  post      = "https://aws.amazon.com/blogs/messaging-and-targeting/isolate-email-suppression-per-tenant-with-amazon-ses/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #49357, #50861"
  state     = "covered"
  work      = true
  same      = [50861]
  expect {
    number   = 49357
    category = "already_tracked"
  }
}

case "decision-post-covered-keep-inference-running-through-regional" {
  post      = "https://aws.amazon.com/blogs/machine-learning/keep-inference-running-through-regional-capacity-shortfalls-with-cross-region-inference-routing-in-amazon-sagemaker-ai/"
  as_of     = "2026-11-20T16:06:50Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-20: #51090, #51092"
  state     = "covered"
  work      = true
  same      = [51092]
  expect {
    number   = 51090
    category = "already_tracked"
  }
}

case "decision-post-covered-managed-tiered-kv-cache-and-intelligent" {
  post      = "https://aws.amazon.com/blogs/machine-learning/managed-tiered-kv-cache-and-intelligent-routing-for-amazon-sagemaker-hyperpod/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #51143"
  state     = "covered"
  work      = true
  expect {
    number   = 51143
    category = "already_tracked"
  }
}

case "decision-post-covered-migrate-mlflow-tracking-servers-to-amazo" {
  post      = "https://aws.amazon.com/blogs/machine-learning/migrate-mlflow-tracking-servers-to-amazon-sagemaker-ai-with-serverless-mlflow/"
  as_of     = "2026-11-24T20:31:02Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #45565"
  state     = "covered"
  work      = true
  expect {
    number   = 45565
    category = "already_implemented"
  }
}

case "decision-post-covered-net-10-runtime-now-available-in-aws-lamb" {
  post      = "https://aws.amazon.com/blogs/compute/net-10-runtime-now-available-in-aws-lambda/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #45888"
  state     = "covered"
  work      = true
  expect {
    number   = 45888
    category = "previously_considered"
  }
}

case "decision-post-covered-new-in-terraform-manage-global-secondary" {
  post      = "https://aws.amazon.com/blogs/database/new-in-terraform-manage-global-secondary-index-drift-in-amazon-dynamodb/"
  as_of     = "2026-11-24T20:13:44Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #47747"
  state     = "covered"
  work      = true
  expect {
    number   = 47747
    category = "already_implemented"
  }
}

case "decision-post-covered-persist-session-state-with-filesystem-co" {
  post      = "https://aws.amazon.com/blogs/machine-learning/persist-session-state-with-filesystem-configuration-and-execute-shell-commands/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #47810"
  state     = "covered"
  work      = true
  expect {
    number   = 47810
    category = "already_implemented"
  }
}

case "decision-post-covered-power-up-your-ml-workflows-with-interact" {
  post      = "https://aws.amazon.com/blogs/machine-learning/power-up-your-ml-workflows-with-interactive-ides-on-sagemaker-hyperpod/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #51143"
  state     = "covered"
  work      = true
  expect {
    number   = 51143
    category = "already_tracked"
  }
}

case "decision-post-covered-reference-your-own-aws-secrets-manager-s" {
  post      = "https://aws.amazon.com/blogs/machine-learning/reference-your-own-aws-secrets-manager-secrets-in-amazon-bedrock-agentcore-identity/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48629"
  state     = "covered"
  work      = true
  same      = [49880]
  expect {
    number   = 48629
    category = "already_implemented"
  }
}

case "decision-post-covered-run-isolated-sandboxes-with-full-lifecyc" {
  post      = "https://aws.amazon.com/blogs/aws/run-isolated-sandboxes-with-full-lifecycle-control-aws-lambda-introduces-microvms/"
  as_of     = "2026-11-24T18:38:04Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48526, #48897"
  state     = "covered"
  work      = true
  same      = [48897]
  expect {
    number   = 48526
    category = "previously_considered"
  }
}

case "decision-post-covered-scale-fine-grained-permissions-across-wa" {
  post      = "https://aws.amazon.com/blogs/big-data/scale-fine-grained-permissions-across-warehouses-with-amazon-redshift-and-aws-iam-identity-center/"
  as_of     = "2026-11-24T20:13:44Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48181, #47866"
  state     = "covered"
  work      = true
  same      = [47866]
  expect {
    number   = 48181
    category = "already_tracked"
  }
}

case "decision-post-covered-scope-workloads-and-share-resilience-pol" {
  post      = "https://aws.amazon.com/blogs/architecture/scope-workloads-and-share-resilience-policies-with-aws-resilience-hub/"
  as_of     = "2026-11-20T15:35:02Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-20: #50241"
  state     = "covered"
  work      = true
  expect {
    number   = 50241
    category = "already_implemented"
  }
}

case "decision-post-covered-secure-ai-agents-with-policy-and-lambda" {
  post      = "https://aws.amazon.com/blogs/machine-learning/secure-ai-agents-with-policy-and-lambda-interceptors-in-amazon-bedrock-agentcore-gateway/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #45331"
  state     = "covered"
  work      = true
  expect {
    number   = 45331
    category = "previously_considered"
  }
}

case "decision-post-covered-securely-connect-aws-devops-agent-to-pri" {
  post      = "https://aws.amazon.com/blogs/devops/securely-connect-aws-devops-agent-to-private-services-in-your-vpcs/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48148"
  state     = "covered"
  work      = true
  expect {
    number   = 48148
    category = "already_tracked"
  }
}

case "decision-post-covered-securing-egress-architectures-with-netwo" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/securing-egress-architectures-with-network-firewall-proxy/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #46939"
  state     = "covered"
  work      = true
  same      = [45265]
  expect {
    number   = 46939
    category = "previously_considered"
  }
}

case "decision-post-covered-session-policies-for-amazon-eks-pod-iden" {
  post      = "https://aws.amazon.com/blogs/containers/session-policies-for-amazon-eks-pod-identity/"
  as_of     = "2026-11-24T20:13:44Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48869"
  state     = "covered"
  work      = true
  expect {
    number   = 48869
    category = "already_implemented"
  }
}

case "decision-post-covered-simplify-data-integration-using-zero-etl" {
  post      = "https://aws.amazon.com/blogs/database/simplify-data-integration-using-zero-etl-from-self-managed-databases-to-amazon-redshift/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #44368"
  state     = "covered"
  work      = true
  expect {
    number   = 44368
    category = "already_tracked"
  }
}

case "decision-post-covered-simplify-multi-warehouse-data-governance" {
  post      = "https://aws.amazon.com/blogs/big-data/simplify-multi-warehouse-data-governance-with-amazon-redshift-federated-permissions/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48181, #47866"
  state     = "covered"
  work      = true
  same      = [47866]
  expect {
    number   = 48181
    category = "already_tracked"
  }
}

case "decision-post-covered-the-future-of-managing-agents-at-scale-a" {
  post      = "https://aws.amazon.com/blogs/machine-learning/the-future-of-managing-agents-at-scale-aws-agent-registry-now-in-preview/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48314"
  state     = "covered"
  work      = true
  same      = [48501, 48575]
  expect {
    number   = 48314
    category = "already_implemented"
  }
}

case "decision-post-covered-the-new-agentcore-runtime-elastic-optimi" {
  post      = "https://aws.amazon.com/blogs/machine-learning/the-new-agentcore-runtime-elastic-optimized-and-consistently-fast-starts/"
  as_of     = "2026-11-20T15:54:41Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-20: #50081"
  state     = "covered"
  work      = true
  same      = [50236, 50244]
  expect {
    number   = 50081
    category = "already_implemented"
  }
}

case "decision-post-covered-track-amazon-bedrock-costs-by-caller-ide" {
  post      = "https://aws.amazon.com/blogs/aws-cloud-financial-management/track-amazon-bedrock-costs-by-caller-identity-with-iam-based-cost-allocation/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48691"
  state     = "covered"
  work      = true
  expect {
    number   = 48691
    category = "already_tracked"
  }
}

case "decision-post-covered-track-machine-learning-experiments-with" {
  post      = "https://aws.amazon.com/blogs/machine-learning/track-machine-learning-experiments-with-mlflow-on-amazon-sagemaker-using-snowflake-integration/"
  as_of     = "2026-11-24T20:31:02Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #45565"
  state     = "covered"
  work      = true
  expect {
    number   = 45565
    category = "already_implemented"
  }
}

case "decision-post-covered-troubleshoot-amazon-workspaces-personal" {
  post      = "https://aws.amazon.com/blogs/desktop-and-application-streaming/troubleshoot-amazon-workspaces-personal-issues-faster-with-workspaces-advisor/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #51125"
  state     = "covered"
  work      = true
  expect {
    number   = 51125
    category = "already_tracked"
  }
}

case "decision-post-covered-unlock-license-mobility-with-bring-your" {
  post      = "https://aws.amazon.com/blogs/database/unlock-license-mobility-with-bring-your-own-media-on-fully-managed-amazon-rds-for-sql-server/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #48667"
  state     = "covered"
  work      = true
  expect {
    number   = 48667
    category = "already_tracked"
  }
}

case "decision-post-covered-upgrade-business-messaging-with-rcs-on-a" {
  post      = "https://aws.amazon.com/blogs/messaging-and-targeting/upgrade-business-messaging-with-rcs-on-aws/"
  as_of     = "2026-11-24T19:58:38Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #49444"
  state     = "covered"
  work      = true
  expect {
    number   = 49444
    category = "already_tracked"
  }
}

case "decision-post-covered-vmware-cloud-foundation-vcf-9-0-and-9-1" {
  post      = "https://aws.amazon.com/blogs/migration-and-modernization/vmware-cloud-foundation-vcf-9-0-and-9-1-on-amazon-evs/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #43732"
  state     = "covered"
  work      = true
  expect {
    number   = 43732
    category = "already_tracked"
  }
}

case "decision-post-covered-whats-new-amazon-evs-now-offers-windows" {
  post      = "https://aws.amazon.com/blogs/migration-and-modernization/whats-new-amazon-evs-now-offers-windows-server-licensing-for-your-vmware-migrations/"
  as_of     = "2026-11-24T20:00:54Z"
  kind      = "decision-post-covered"
  note      = "harvested from the duplicate decision of 2026-11-24: #43732"
  state     = "covered"
  work      = true
  expect {
    number   = 43732
    category = "already_tracked"
  }
}

case "decision-post-gap-accelerate-cloud-development-with-docker" {
  post      = "https://aws.amazon.com/blogs/desktop-and-application-streaming/accelerate-cloud-development-with-docker-desktop-on-amazon-workspaces/"
  as_of     = "2026-11-24T18:41:49Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51313"
  state     = "open"
  work      = true
}

case "decision-post-gap-amazon-polly-launches-voice-cloning-a-un" {
  post      = "https://aws.amazon.com/blogs/machine-learning/amazon-polly-launches-voice-cloning-a-unique-voice-for-your-brand/"
  as_of     = "2026-11-20T14:52:32Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51154"
  state     = "open"
  work      = true
}

case "decision-post-gap-announcing-amazon-textract-insights-veri" {
  post      = "https://aws.amazon.com/blogs/machine-learning/announcing-amazon-textract-insights-verifiable-generative-ai-for-documents/"
  as_of     = "2026-11-20T22:18:08Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51188, #51189, #51190"
  state     = "open"
  work      = true
}

case "decision-post-gap-announcing-custom-execution-roles-for-aw" {
  post      = "https://aws.amazon.com/blogs/devops/announcing-custom-execution-roles-for-aws-cloudformation-stacksets/"
  as_of     = "2026-11-20T14:52:16Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51150"
  state     = "open"
  work      = true
}

case "decision-post-gap-announcing-in-place-upgrades-from-standa" {
  post      = "https://aws.amazon.com/blogs/big-data/announcing-in-place-upgrades-from-standard-brokers-to-express-brokers-for-amazon-msk/"
  as_of     = "2026-11-20T14:52:35Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51155"
  state     = "open"
  work      = true
}

case "decision-post-gap-announcing-the-general-availability-of-a" {
  post      = "https://aws.amazon.com/blogs/security/announcing-the-general-availability-of-aws-assurance/"
  as_of     = "2026-12-02T13:54:37Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-12-02: filed #51534"
  state     = "open"
  work      = true
}

case "decision-post-gap-authenticate-with-private-key-jwt-using" {
  post      = "https://aws.amazon.com/blogs/machine-learning/authenticate-with-private-key-jwt-using-amazon-bedrock-agentcore-identity/"
  as_of     = "2026-11-24T18:42:02Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51317"
  state     = "open"
  work      = true
}

case "decision-post-gap-auto-optimize-your-amazon-opensearch-ser" {
  post      = "https://aws.amazon.com/blogs/big-data/auto-optimize-your-amazon-opensearch-service-vector-database/"
  as_of     = "2026-11-24T20:36:46Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51341"
  state     = "open"
  work      = true
  different = [50011]
}

case "decision-post-gap-aws-builds-for-more-ambitious-agents" {
  post      = "https://aws.amazon.com/blogs/aws/aws-builds-for-more-ambitious-agents/"
  as_of     = "2026-12-02T13:53:36Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-12-02: filed #51519, #51522"
  state     = "open"
  work      = true
}

case "decision-post-gap-aws-builds-new-paths-from-idea-to-app-fo" {
  post      = "https://aws.amazon.com/blogs/aws/aws-builds-new-paths-from-idea-to-app-for-developers/"
  as_of     = "2026-12-01T13:51:43Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-12-01: filed #51484, #51485, #51486, #51487, #51488, #51489, #51490, #51491, #51492"
  state     = "open"
  work      = true
}

case "decision-post-gap-aws-certificate-manager-will-discontinue" {
  post      = "https://aws.amazon.com/blogs/security/aws-certificate-manager-will-discontinue-email-validation-to-prove-domain-validation-for-certificates/"
  as_of     = "2026-11-24T18:41:59Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51316"
  state     = "open"
  work      = true
}

case "decision-post-gap-aws-helps-agents-do-more-with-your-data" {
  post      = "https://aws.amazon.com/blogs/aws/aws-helps-agents-do-more-with-your-data/"
  as_of     = "2026-12-02T13:54:40Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-12-03: filed #51539, #51540, #51542, #51543, #51535"
  state     = "open"
  work      = true
}

case "decision-post-gap-aws-is-making-a-higher-standard-of-secur" {
  post      = "https://aws.amazon.com/blogs/aws/aws-is-making-a-higher-standard-of-security-possible/"
  as_of     = "2026-12-02T13:53:08Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-12-02: filed #51512, #51524, #51531, #51534"
  state     = "open"
  work      = true
}

case "decision-post-gap-build-billion-scale-vector-databases-in" {
  post      = "https://aws.amazon.com/blogs/big-data/build-billion-scale-vector-databases-in-under-an-hour-with-gpu-acceleration-on-amazon-opensearch-service/"
  as_of     = "2026-11-24T20:36:46Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51341"
  state     = "open"
  work      = true
  different = [50011]
}

case "decision-post-gap-build-reliable-ai-agents-for-ui-workflow" {
  post      = "https://aws.amazon.com/blogs/aws/build-reliable-ai-agents-for-ui-workflow-automation-with-amazon-nova-act-now-generally-available/"
  as_of     = "2026-11-24T20:36:53Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51343"
  state     = "open"
  work      = true
}

case "decision-post-gap-centralize-your-multicloud-management-in" {
  post      = "https://aws.amazon.com/blogs/multicloud/centralize-your-multicloud-management-in-aws-systems-manager-with-automated-onboarding-and-simplified-pricing/"
  as_of     = "2026-11-24T18:42:09Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51319"
  state     = "open"
  work      = true
}

case "decision-post-gap-customize-ad-workflows-with-aws-elementa" {
  post      = "https://aws.amazon.com/blogs/media/customize-ad-workflows-with-aws-elemental-mediatailor-monetization-functions/"
  as_of     = "2026-11-24T20:05:41Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51332"
  state     = "open"
  work      = true
}

case "decision-post-gap-deep-dive-into-amazon-eks-certificate-au" {
  post      = "https://aws.amazon.com/blogs/containers/deep-dive-into-amazon-eks-certificate-authority-rotation/"
  as_of     = "2026-11-24T18:41:52Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51314, #51315"
  state     = "open"
  work      = true
}

case "decision-post-gap-fast-failover-with-amazon-route-53-priva" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/fast-failover-with-amazon-route-53-private-endpoint-health-checks/"
  as_of     = "2026-11-20T14:52:23Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51152, #51153"
  state     = "open"
  work      = true
}

case "decision-post-gap-from-instant-aurora-postgresql-databases" {
  post      = "https://aws.amazon.com/blogs/database/from-instant-aurora-postgresql-databases-to-production-ready-in-your-vpc/"
  as_of     = "2026-11-20T14:52:38Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51156"
  state     = "open"
  work      = true
}

case "decision-post-gap-from-prompt-to-pipeline-ai-powered-bioin" {
  post      = "https://aws.amazon.com/blogs/industries/from-prompt-to-pipeline-ai-powered-bioinformatics-workflow-development-with-kiro-and-aws-healthomics/"
  as_of     = "2026-11-24T20:17:59Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51338"
  state     = "open"
  work      = true
}

case "decision-post-gap-generate-live-subtitles-with-aws-element" {
  post      = "https://aws.amazon.com/blogs/media/generate-live-subtitles-with-aws-elemental-inference-smart-subtitles/"
  as_of     = "2026-11-24T18:42:13Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51320, #51323"
  state     = "open"
  work      = true
}

case "decision-post-gap-govern-and-discover-records-with-common" {
  post      = "https://aws.amazon.com/blogs/machine-learning/govern-and-discover-records-with-common-metadata-in-aws-agent-registry/"
  as_of     = "2026-11-20T16:19:31Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51177"
  state     = "open"
  work      = true
}

case "decision-post-gap-how-aws-iam-role-manager-rethinks-the-st" {
  post      = "https://aws.amazon.com/blogs/security/how-aws-iam-role-manager-rethinks-the-starting-point-for-iam-roles/"
  as_of     = "2026-11-24T18:44:52Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51321"
  state     = "open"
  work      = true
}

case "decision-post-gap-introducing-amazon-connect-health-agenti" {
  post      = "https://aws.amazon.com/blogs/industries/introducing-amazon-connect-health-agentic-ai-for-healthcare-built-for-the-people-who-deliver-it/"
  as_of     = "2026-11-24T20:17:56Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51337"
  state     = "open"
  work      = true
}

case "decision-post-gap-introducing-amazon-gamelift-servers-ddos" {
  post      = "https://aws.amazon.com/blogs/gametech/introducing-amazon-gamelift-servers-ddos-protection/"
  as_of     = "2026-11-24T20:17:45Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51334"
  state     = "open"
  work      = true
}

case "decision-post-gap-introducing-amazon-simple-email-service" {
  post      = "https://aws.amazon.com/blogs/messaging-and-targeting/introducing-amazon-simple-email-service-ses-pricing-plans/"
  as_of     = "2026-11-24T18:42:06Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51318"
  state     = "open"
  work      = true
}

case "decision-post-gap-introducing-apache-iceberg-materialized" {
  post      = "https://aws.amazon.com/blogs/big-data/introducing-apache-iceberg-materialized-views-in-aws-glue-data-catalog/"
  as_of     = "2026-11-24T20:36:49Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51342"
  state     = "open"
  work      = true
}

case "decision-post-gap-introducing-filtered-export-from-amazon" {
  post      = "https://aws.amazon.com/blogs/database/introducing-filtered-export-from-amazon-dynamodb-to-amazon-s3/"
  as_of     = "2026-11-20T16:19:17Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51172"
  state     = "open"
  work      = true
}

case "decision-post-gap-introducing-managed-cluster-extensions-f" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-managed-cluster-extensions-for-observability-and-user-management-in-amazon-sagemaker-hyperpod-slurm/"
  as_of     = "2026-11-21T01:21:24Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-21: filed #51202"
  state     = "open"
  work      = true
}

case "decision-post-gap-introducing-mtls-for-network-load-balanc" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/introducing-mtls-for-network-load-balancer/"
  as_of     = "2026-11-20T14:52:20Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51151"
  state     = "open"
  work      = true
}

case "decision-post-gap-introducing-pre-warming-for-amazon-keysp" {
  post      = "https://aws.amazon.com/blogs/database/introducing-pre-warming-for-amazon-keyspaces-tables/"
  as_of     = "2026-11-24T20:36:40Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51339"
  state     = "open"
  work      = true
}

case "decision-post-gap-know-the-identity-behind-the-role-author" {
  post      = "https://aws.amazon.com/blogs/security/know-the-identity-behind-the-role-authorize-and-audit-with-trusted-identity-propagation/"
  as_of     = "2026-11-24T14:46:36Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51296, #51297, #51298"
  state     = "open"
  work      = true
}

case "decision-post-gap-migrate-an-oauth-2-0-authenticated-apach" {
  post      = "https://aws.amazon.com/blogs/big-data/migrate-an-oauth-2-0-authenticated-apache-kafka-cluster-to-amazon-msk-with-msk-replicator/"
  as_of     = "2026-11-20T16:19:22Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51174"
  state     = "open"
  work      = true
}

case "decision-post-gap-monetize-your-live-streams-using-amazon" {
  post      = "https://aws.amazon.com/blogs/media/monetize-your-live-streams-using-amazon-ivs-server-side-ad-insertion/"
  as_of     = "2026-11-24T20:05:33Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51330, #51331"
  state     = "open"
  work      = true
}

case "decision-post-gap-optimize-long-term-video-storage-costs-w" {
  post      = "https://aws.amazon.com/blogs/iot/optimize-long-term-video-storage-costs-with-amazon-kinesis-video-streams-warm-storage-tier/"
  as_of     = "2026-11-24T20:36:43Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51340"
  state     = "open"
  work      = true
}

case "decision-post-gap-optimize-unused-capacity-with-amazon-ec2" {
  post      = "https://aws.amazon.com/blogs/compute/optimize-unused-capacity-with-amazon-ec2-interruptible-capacity-reservations/"
  as_of     = "2026-11-24T20:52:39Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51346"
  state     = "open"
  work      = true
}

case "decision-post-gap-preview-web-apps-live-as-your-coding-age" {
  post      = "https://aws.amazon.com/blogs/machine-learning/preview-web-apps-live-as-your-coding-agent-builds-them-with-amazon-bedrock-agentcore-runtime/"
  as_of     = "2026-11-20T16:19:14Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51171"
  state     = "open"
  work      = true
}

case "decision-post-gap-private-certificate-authority-support-in" {
  post      = "https://aws.amazon.com/blogs/machine-learning/private-certificate-authority-support-in-amazon-bedrock-agentcore-identity/"
  as_of     = "2026-11-20T14:52:41Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51157, #51158, #51159"
  state     = "open"
  work      = true
}

case "decision-post-gap-protect-on-premises-and-self-managed-wor" {
  post      = "https://aws.amazon.com/blogs/storage/protect-on-premises-and-self-managed-workloads-with-aws-backup/"
  as_of     = "2026-11-30T15:53:48Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-30: filed #51416, #51417, #51418, #51419, #51420, #51421, #51422, #51423"
  state     = "open"
  work      = true
}

case "decision-post-gap-protecting-game-servers-from-ddos-attack" {
  post      = "https://aws.amazon.com/blogs/gametech/protecting-game-servers-from-ddos-attacks-with-amazon-gamelift-servers/"
  as_of     = "2026-11-20T16:19:25Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51175"
  state     = "open"
  work      = true
}

case "decision-post-gap-reduce-amazon-dynamodb-backup-storage-co" {
  post      = "https://aws.amazon.com/blogs/storage/reduce-amazon-dynamodb-backup-storage-costs-with-incremental-backups-in-aws-backup/"
  as_of     = "2026-11-21T01:21:30Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-21: filed #51204"
  state     = "open"
  work      = true
}

case "decision-post-gap-reduce-llm-latency-with-prefix-aware-rou" {
  post      = "https://aws.amazon.com/blogs/machine-learning/reduce-llm-latency-with-prefix-aware-routing-on-amazon-sagemaker-inference/"
  as_of     = "2026-11-20T16:19:19Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51173"
  state     = "open"
  work      = true
}

case "decision-post-gap-reinforcement-fine-tuning-on-amazon-bedr" {
  post      = "https://aws.amazon.com/blogs/machine-learning/reinforcement-fine-tuning-on-amazon-bedrock-with-openai-compatible-apis-a-technical-walkthrough/"
  as_of     = "2026-11-24T20:17:41Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51333"
  state     = "open"
  work      = true
}

case "decision-post-gap-restrict-aws-management-console-access-t" {
  post      = "https://aws.amazon.com/blogs/security/restrict-aws-management-console-access-to-expected-networks-with-sign-in-resource-based-policies-and-rcps/"
  as_of     = "2026-11-24T18:44:55Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51322"
  state     = "open"
  work      = true
}

case "decision-post-gap-scope-down-permissions-of-existing-sessi" {
  post      = "https://aws.amazon.com/blogs/security/scope-down-permissions-of-existing-sessions-using-aws-sts-getscopedcredentials/"
  as_of     = "2026-11-21T01:21:27Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-21: filed #51203"
  state     = "open"
  work      = true
}

case "decision-post-gap-simplify-dashboard-drill-down-with-the-a" {
  post      = "https://aws.amazon.com/blogs/machine-learning/simplify-dashboard-drill-down-with-the-amazon-quick-sight-hierarchy-filter/"
  as_of     = "2026-11-20T16:19:34Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51178"
  state     = "open"
  work      = true
}

case "decision-post-gap-transform-live-video-for-mobile-audience" {
  post      = "https://aws.amazon.com/blogs/aws/transform-live-video-for-mobile-audiences-with-aws-elemental-inference/"
  as_of     = "2026-11-24T20:17:49Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51335"
  state     = "open"
  work      = true
}

case "decision-post-gap-troubleshoot-game-session-placement-with" {
  post      = "https://aws.amazon.com/blogs/gametech/troubleshoot-game-session-placement-with-amazon-gamelift-servers/"
  as_of     = "2026-11-20T16:19:28Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51176"
  state     = "open"
  work      = true
}

case "decision-post-gap-use-amazon-ecr-global-authentication-tok" {
  post      = "https://aws.amazon.com/blogs/containers/use-amazon-ecr-global-authentication-token-across-aws-regions/"
  as_of     = "2026-11-20T22:18:19Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-20: filed #51191"
  state     = "open"
  work      = true
}

case "decision-post-gap-use-default-encryption-at-rest-for-new-a" {
  post      = "https://aws.amazon.com/blogs/database/use-default-encryption-at-rest-for-new-amazon-aurora-clusters/"
  as_of     = "2026-11-24T20:17:52Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51336"
  state     = "open"
  work      = true
}

case "decision-post-gap-working-with-nested-virtualization-on-am" {
  post      = "https://aws.amazon.com/blogs/desktop-and-application-streaming/working-with-nested-virtualization-on-amazon-workspaces/"
  as_of     = "2026-11-24T18:41:49Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-24: filed #51313"
  state     = "open"
  work      = true
}

case "decision-post-gap-writing-aws-waf-policy-for-webbotauth-bo" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/writing-aws-waf-policy-for-webbotauth-bots-registered-with-aws-agent-registry/"
  as_of     = "2026-11-21T01:21:32Z"
  kind      = "decision-post-gap"
  note      = "harvested from the created decision of 2026-11-21: filed #51205"
  state     = "open"
  work      = true
}

case "decision-post-no-work-20-years-in-the-aws-cloud-how-time-flies" {
  post      = "https://aws.amazon.com/blogs/aws/20-years-in-the-aws-cloud-how-time-flies/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-2025-top-10-announcements-for-aws-cloud" {
  post      = "https://aws.amazon.com/blogs/mt/2025-top-10-announcements-for-aws-cloud-operations/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-no-work"
  note      = "roundup or company news; no API"
  work      = false
}

case "decision-post-no-work-2026-aws-cybervadis-report-now-available" {
  post      = "https://aws.amazon.com/blogs/security/2026-aws-cybervadis-report-now-available-for-due-diligence-on-third-party-suppliers/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "compliance report or certification; no API"
  work      = false
}

case "decision-post-no-work-2026-iso-and-csa-star-certificates-are-n" {
  post      = "https://aws.amazon.com/blogs/security/2026-iso-and-csa-star-certificates-are-now-available-with-two-additional-services/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "compliance report or certification; no API"
  work      = false
}

case "decision-post-no-work-2026-phase-1a-irap-report-is-now-availab" {
  post      = "https://aws.amazon.com/blogs/security/2026-phase-1a-irap-report-is-now-available-on-aws-artifact-for-australian-customers/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "compliance report or certification; no API"
  work      = false
}

case "decision-post-no-work-3-year-anniversary-news-about-aws-europe" {
  post      = "https://aws.amazon.com/blogs/alps/3-year-anniversary-news-about-aws-europe-zurich-region/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-32-new-or-updated-datasets-available-on" {
  post      = "https://aws.amazon.com/blogs/publicsector/32-new-or-updated-datasets-available-on-the-registry-of-open-data-on-aws/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-a-new-way-to-keep-your-aws-certification" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/a-new-way-to-keep-your-aws-certification-current/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "training or certification program; no API"
  work      = false
}

case "decision-post-no-work-a-year-of-expanding-choice-for-vmware-cu" {
  post      = "https://aws.amazon.com/blogs/migration-and-modernization/a-year-of-expanding-choice-for-vmware-customers-on-aws/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "engine or instance type version"
  work      = false
}

case "decision-post-no-work-a2a-interoperability-between-aws-and-sap" {
  post      = "https://aws.amazon.com/blogs/awsforsap/a2a-interoperability-between-aws-and-sap/"
  as_of     = "2026-11-21T01:22:47Z"
  kind      = "decision-post-no-work"
  note      = "SAP agent interoperability; no AWS API change"
  work      = false
}

case "decision-post-no-work-accelerate-agentic-ai-with-nvidia-nemotr" {
  post      = "https://aws.amazon.com/blogs/machine-learning/accelerate-agentic-ai-with-nvidia-nemotron-models-on-amazon-eks-and-sagemaker-hyperpod-eks/"
  as_of     = "2026-11-20T15:32:46Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-accelerate-apache-hive-read-and-write-on" {
  post      = "https://aws.amazon.com/blogs/big-data/accelerate-apache-hive-read-and-write-on-amazon-emr-using-enhanced-s3a/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-accelerate-apache-spark-debugging-on-ama" {
  post      = "https://aws.amazon.com/blogs/big-data/accelerate-apache-spark-debugging-on-amazon-emr-with-aws-devops-agent/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-accelerate-autonomous-incident-resolutio" {
  post      = "https://aws.amazon.com/blogs/devops/accelerate-autonomous-incident-resolutions-using-the-datadog-mcp-server-and-aws-devops-agent-in-preview/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-accelerate-cyber-defense-with-openai-and" {
  post      = "https://aws.amazon.com/blogs/machine-learning/accelerate-cyber-defense-with-openai-and-aws-daybreak-red-daybreak-blue-now-available-to-eligible-customers-on-amazon-bedrock/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-accelerate-database-migration-to-amazon" {
  post      = "https://aws.amazon.com/blogs/database/accelerate-database-migration-to-amazon-aurora-dsql-with-kiro-and-amazon-bedrock-agentcore/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-accelerate-database-modernization-with-a" {
  post      = "https://aws.amazon.com/blogs/database/accelerate-database-modernization-with-agentic-ai-in-aws-dms-schema-conversion/"
  as_of     = "2026-11-24T18:38:06Z"
  kind      = "decision-post-no-work"
  note      = "how-to guide; no new API"
  work      = false
}

case "decision-post-no-work-accelerate-ml-feature-pipelines-with-new" {
  post      = "https://aws.amazon.com/blogs/machine-learning/accelerate-ml-feature-pipelines-with-new-capabilities-in-amazon-sagemaker-feature-store/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-accelerate-spark-on-emr-serverless-with" {
  post      = "https://aws.amazon.com/blogs/big-data/accelerate-spark-on-emr-serverless-with-larger-workers-and-shuffle-optimized-disks/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-accelerate-vdi-migration-to-the-cloud-th" {
  post      = "https://aws.amazon.com/blogs/desktop-and-application-streaming/accelerate-vdi-migration-to-the-cloud-the-amazon-workspaces-migrations-badge/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "training or certification program; no API"
  work      = false
}

case "decision-post-no-work-accelerate-your-business-intelligence-sk" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/accelerate-your-business-intelligence-skills-with-aws-jam-and-amazon-quick/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-accelerating-hpc-deployment-with-aws-par" {
  post      = "https://aws.amazon.com/blogs/hpc/accelerating-hpc-deployment-with-aws-parallel-computing-service-and-kiro-cli/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-accelerating-manufacturing-workloads-wit" {
  post      = "https://aws.amazon.com/blogs/industries/accelerating-manufacturing-workloads-with-the-aws-well-architected-modern-industrial-data-lens/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-accelerating-the-adoption-of-post-quantu" {
  post      = "https://aws.amazon.com/blogs/security/accelerating-the-adoption-of-post-quantum-cryptography/"
  as_of     = "2026-12-03T15:41:03Z"
  kind      = "decision-post-no-work"
  note      = "policy statement on NSA PQC guidance; no new feature"
  work      = false
}

case "decision-post-no-work-access-amazon-s3-data-files-directly-usi" {
  post      = "https://aws.amazon.com/blogs/big-data/access-amazon-s3-data-files-directly-using-aws-lake-formation-permissions/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-access-openai-gpt-models-on-amazon-bedro" {
  post      = "https://aws.amazon.com/blogs/machine-learning/access-openai-gpt-models-on-amazon-bedrock-from-canada-with-cross-region-inference/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-accessing-openai-gpt-5-6-models-on-amazo" {
  post      = "https://aws.amazon.com/blogs/machine-learning/accessing-openai-gpt-5-6-models-on-amazon-bedrock-from-australia-with-global-cross-region-inference/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-achieve-2x-faster-data-lake-query-perfor" {
  post      = "https://aws.amazon.com/blogs/big-data/achieve-2x-faster-data-lake-query-performance-with-apache-iceberg-on-amazon-redshift/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-no-work"
  note      = "engine or runtime performance; no API"
  work      = false
}

case "decision-post-no-work-achieve-near-zero-downtime-database-main" {
  post      = "https://aws.amazon.com/blogs/database/achieve-near-zero-downtime-database-maintenance-by-using-blue-green-deployments-with-aws-jdbc-driver/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-achieving-cnil-eu-eprivacy-compliance-fo" {
  post      = "https://aws.amazon.com/blogs/messaging-and-targeting/achieving-cnil-eu-eprivacy-compliance-for-email-tracking-with-amazon-ses/"
  as_of     = "2026-11-20T16:20:53Z"
  kind      = "decision-post-no-work"
  note      = "SendEmail and SendBulkEmail request option; no resource"
  work      = false
}

case "decision-post-no-work-add-community-skills-and-partner-connect" {
  post      = "https://aws.amazon.com/blogs/mt/add-community-skills-and-partner-connectors-to-aws-devops-agent/"
  as_of     = "2026-11-20T16:08:15Z"
  kind      = "decision-post-no-work"
  note      = "skills catalog and partner connectors are console features; no API change"
  work      = false
}

case "decision-post-no-work-adding-custom-domains-to-aws-lambda-micr" {
  post      = "https://aws.amazon.com/blogs/compute/adding-custom-domains-to-aws-lambda-microvms-with-application-load-balancer/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-adding-persistent-game-saves-to-amazon-g" {
  post      = "https://aws.amazon.com/blogs/gametech/adding-persistent-game-saves-to-amazon-gamelift-streams/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "data plane or runtime feature; no resource"
  work      = false
}

case "decision-post-no-work-advancing-water-stewardship-at-aws-new-w" {
  post      = "https://aws.amazon.com/blogs/infrastructure-sustainability/advancing-water-stewardship-at-aws-new-water-withdrawals-data-now-available-in-the-aws-sustainability-console/"
  as_of     = "2026-11-24T18:38:06Z"
  kind      = "decision-post-no-work"
  note      = "reporting data source only; no Terraform work"
  work      = false
}

case "decision-post-no-work-agent-guided-workflows-to-accelerate-mod" {
  post      = "https://aws.amazon.com/blogs/machine-learning/agent-guided-workflows-to-accelerate-model-customization-in-amazon-sagemaker-ai/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-agentic-observability-with-amazon-opense" {
  post      = "https://aws.amazon.com/blogs/machine-learning/agentic-observability-with-amazon-opensearch-service-mcp-apps/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-agentic-resource-discovery-ard-an-open-s" {
  post      = "https://aws.amazon.com/blogs/machine-learning/agentic-resource-discovery-ard-an-open-specification-for-agent-discovery/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "open source SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-agentic-security-detection-and-response" {
  post      = "https://aws.amazon.com/blogs/security/agentic-security-detection-and-response-at-machine-speed/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-ai-assisted-data-development-with-kiro-a" {
  post      = "https://aws.amazon.com/blogs/big-data/ai-assisted-data-development-with-kiro-and-sagemaker-unified-studio/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "console, tool, or SDK feature; no API"
  work      = false
}

case "decision-post-no-work-ai-for-impact-aws-awards-imagine-grants" {
  post      = "https://aws.amazon.com/blogs/publicsector/ai-for-impact-aws-awards-imagine-grants-to-pioneering-nonprofits-across-three-continents/"
  as_of     = "2026-11-24T20:30:54Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-ai-native-full-stack-web-apps-with-verce" {
  post      = "https://aws.amazon.com/blogs/database/ai-native-full-stack-web-apps-with-vercel-and-aws-databases/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-ai-powered-bi-with-snowflake-and-amazon" {
  post      = "https://aws.amazon.com/blogs/machine-learning/ai-powered-bi-with-snowflake-and-amazon-quick/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-amazon-athena-duckdb-faster-analytics-qu" {
  post      = "https://www.aboutamazon.com/news/aws/amazon-athena-duckdb-faster-analytics-queries"
  as_of     = "2026-12-03T17:06:08Z"
  kind      = "decision-post-no-work"
  note      = "Athena DuckDB queries are runtime; Redshift extension is client-side"
  work      = false
}

case "decision-post-no-work-amazon-aurora-dsql-observability-concept" {
  post      = "https://aws.amazon.com/blogs/database/amazon-aurora-dsql-observability-concepts-and-usage-with-amazon-cloudwatch/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-amazon-aurora-mysql-8-4-is-now-generally" {
  post      = "https://aws.amazon.com/blogs/database/amazon-aurora-mysql-8-4-is-now-generally-available/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-amazon-aurora-postgresql-now-supports-di" {
  post      = "https://aws.amazon.com/blogs/aws/amazon-aurora-postgresql-now-supports-direct-querying-of-apache-iceberg-and-parquet-data-in-your-data-lake/"
  as_of     = "2026-11-20T15:54:16Z"
  kind      = "decision-post-no-work"
  note      = "engine or instance type version"
  work      = false
}

case "decision-post-no-work-amazon-bedrock-agentcore-harness-adds-st" {
  post      = "https://aws.amazon.com/blogs/machine-learning/amazon-bedrock-agentcore-harness-adds-strands-harness-defaults-built-in-tools-and-lifecycle-hooks/"
  as_of     = "2026-11-20T16:08:14Z"
  kind      = "decision-post-no-work"
  note      = "harness allowed tools and lifecycle hooks are existing arguments; defaults apply automatically"
  work      = false
}

case "decision-post-no-work-amazon-bedrock-introduces-new-advanced-p" {
  post      = "https://aws.amazon.com/blogs/aws/amazon-bedrock-introduces-new-advanced-prompt-optimization-and-migration-tool/"
  as_of     = "2026-11-24T20:00:54Z"
  kind      = "decision-post-no-work"
  note      = "one-shot optimization job; no lasting resource"
  work      = false
}

case "decision-post-no-work-amazon-connect-ai-business-set" {
  post      = "https://www.aboutamazon.com/news/aws/amazon-connect-ai-business-set"
  as_of     = "2026-12-03T17:06:08Z"
  kind      = "decision-post-no-work"
  note      = "Connect product family announcement; no API"
  work      = false
}

case "decision-post-no-work-amazon-connect-deploy-conversational-ai" {
  post      = "https://aws.amazon.com/blogs/contact-center/amazon-connect-deploy-conversational-ai-in-weeks-not-months/"
  as_of     = "2026-11-24T19:58:41Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-amazon-connect-new-agentic-ai-capabiliti" {
  post      = "https://www.aboutamazon.com/news/aws/amazon-connect-new-agentic-ai-capabilities"
  as_of     = "2026-12-03T17:06:08Z"
  kind      = "decision-post-no-work"
  note      = "Connect re:Invent release has no resource work (simulation, workspace features)"
  work      = false
}

case "decision-post-no-work-amazon-ec2-c8id-m8id-and-r8id-instances" {
  post      = "https://aws.amazon.com/blogs/aws/amazon-ec2-c8id-m8id-and-r8id-instances-with-up-to-22-8-tb-local-nvme-storage-are-generally-available/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-amazon-ec2-c9g-and-c9gd-instances-powere" {
  post      = "https://aws.amazon.com/blogs/aws/amazon-ec2-c9g-and-c9gd-instances-powered-by-aws-graviton5-processors-are-now-available/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance type version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-amazon-ec2-hpc8a-instances-powered-by-5t" {
  post      = "https://aws.amazon.com/blogs/aws/amazon-ec2-hpc8a-instances-powered-by-5th-gen-amd-epyc-processors-are-now-available/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-amazon-ec2-r9g-and-r9gd-instances-powere" {
  post      = "https://aws.amazon.com/blogs/aws/amazon-ec2-r9g-and-r9gd-instances-powered-by-aws-graviton5-processors-are-now-generally-available/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "engine or instance type version"
  work      = false
}

case "decision-post-no-work-amazon-ec2-x8i-instances-powered-by-cust" {
  post      = "https://aws.amazon.com/blogs/aws/amazon-ec2-x8i-instances-powered-by-custom-intel-xeon-6-processors-are-generally-available-for-memory-intensive-workloads/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-amazon-eks-introduces-enhanced-network-p" {
  post      = "https://aws.amazon.com/blogs/containers/amazon-eks-introduces-enhanced-network-policy-capabilities/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-amazon-emr-hbase-on-amazon-s3-transition" {
  post      = "https://aws.amazon.com/blogs/big-data/amazon-emr-hbase-on-amazon-s3-transitioning-to-emr-s3a-with-comparable-emrfs-performance/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-amazon-emr-serverless-eliminates-local-s" {
  post      = "https://aws.amazon.com/blogs/big-data/amazon-emr-serverless-eliminates-local-storage-provisioning-reducing-data-processing-costs-by-up-to-20/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-amazon-evs-expands-support-options-with" {
  post      = "https://aws.amazon.com/blogs/migration-and-modernization/amazon-evs-expands-support-options-with-broadcom/"
  as_of     = "2026-11-24T19:58:41Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-amazon-evs-with-nsx-federation-for-disas" {
  post      = "https://aws.amazon.com/blogs/migration-and-modernization/amazon-evs-with-nsx-federation-for-disaster-recovery-and-multi-site-networking/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-amazon-linux-default-ssm-parameter-will" {
  post      = "https://aws.amazon.com/blogs/compute/amazon-linux-default-ssm-parameter-will-now-track-the-latest-kernel/"
  as_of     = "2026-11-24T18:29:13Z"
  kind      = "decision-post-no-work"
  note      = "service policy or default change; no API"
  work      = false
}

case "decision-post-no-work-amazon-msk-simplifies-configuring-custom" {
  post      = "https://aws.amazon.com/blogs/big-data/amazon-msk-simplifies-configuring-custom-domain-names/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-amazon-opensearch-service-extends-versio" {
  post      = "https://aws.amazon.com/blogs/big-data/amazon-opensearch-service-extends-version-lifecycle-support-timelines/"
  as_of     = "2026-11-24T18:29:13Z"
  kind      = "decision-post-no-work"
  note      = "service policy or default change; no API"
  work      = false
}

case "decision-post-no-work-amazon-polly-delivers-a-major-upgrade-to" {
  post      = "https://aws.amazon.com/blogs/machine-learning/amazon-polly-delivers-a-major-upgrade-to-its-generative-engine/"
  as_of     = "2026-11-20T15:32:46Z"
  kind      = "decision-post-no-work"
  note      = "Polly engine and voices update; no API change"
  work      = false
}

case "decision-post-no-work-amazon-quick-accelerating-the-path-from" {
  post      = "https://aws.amazon.com/blogs/machine-learning/amazon-quick-accelerating-the-path-from-enterprise-data-to-ai-powered-decisions/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-amazon-quick-desktop-ai-assistant" {
  post      = "https://www.aboutamazon.com/news/aws/amazon-quick-desktop-ai-assistant"
  as_of     = "2026-12-03T17:06:08Z"
  kind      = "decision-post-no-work"
  note      = "Quick desktop app; no API"
  work      = false
}

case "decision-post-no-work-amazon-quick-for-microsoft-365-agentic-a" {
  post      = "https://aws.amazon.com/blogs/machine-learning/amazon-quick-for-microsoft-365-agentic-ai-where-you-work/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-amazon-quick-is-now-generally-available" {
  post      = "https://aws.amazon.com/blogs/machine-learning/amazon-quick-is-now-generally-available-on-desktop/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "desktop app; no API change"
  work      = false
}

case "decision-post-no-work-amazon-quick-sight-expands-dashboard-cus" {
  post      = "https://aws.amazon.com/blogs/business-intelligence/amazon-quick-sight-expands-dashboard-customization-in-tables-and-pivot-tables/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-amazon-recognized-as-a-cool-vendor-in-in" {
  post      = "https://aws.amazon.com/blogs/supply-chain/amazon-recognized-as-a-cool-vendor-in-innovations-in-supply-chain-planning-technology/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-amazon-redshift-introduces-aws-graviton" {
  post      = "https://aws.amazon.com/blogs/aws/amazon-redshift-introduces-aws-graviton-based-rg-instances-with-an-integrated-data-lake-query-engine/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-amazon-redshift-rg-faster-and-lower-cost" {
  post      = "https://aws.amazon.com/blogs/big-data/amazon-redshift-rg-faster-and-lower-cost-graviton-powered/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance type version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-amazon-s3-tables-now-support-all-apache" {
  post      = "https://aws.amazon.com/blogs/aws/amazon-s3-tables-now-support-all-apache-iceberg-v3-data-types/"
  as_of     = "2026-11-20T15:54:16Z"
  kind      = "decision-post-no-work"
  note      = "engine or instance type version"
  work      = false
}

case "decision-post-no-work-amazon-s3-vectors-now-supports-metadata" {
  post      = "https://aws.amazon.com/blogs/aws/amazon-s3-vectors-now-supports-metadata-pre-filtering-for-higher-recall-on-filtered-searches/"
  as_of     = "2026-11-20T15:54:16Z"
  kind      = "decision-post-no-work"
  note      = "QueryVectors filter option; no resource or argument"
  work      = false
}

case "decision-post-no-work-amazon-s3-vercel-marketplace-v0" {
  post      = "https://aws.amazon.com/blogs/aws/amazon-s3-vercel-marketplace-v0/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-amazon-sagemaker-ai-introduces-eagle-bas" {
  post      = "https://aws.amazon.com/blogs/machine-learning/amazon-sagemaker-ai-introduces-eagle-based-adaptive-speculative-decoding-to-accelerate-generative-ai-inference/"
  as_of     = "2026-11-24T20:47:37Z"
  kind      = "decision-post-no-work"
  note      = "runtime or inference feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-amazon-sagemaker-ai-now-detects-latency" {
  post      = "https://aws.amazon.com/blogs/machine-learning/amazon-sagemaker-ai-now-detects-latency-drift-idle-gpus-and-missed-optimizations-on-your-inference-endpoints/"
  as_of     = "2026-11-20T16:08:14Z"
  kind      = "decision-post-no-work"
  note      = "detections and recommendations are read-only; no resource"
  work      = false
}

case "decision-post-no-work-amazon-sagemaker-ai-now-hosting-nvidia-e" {
  post      = "https://aws.amazon.com/blogs/compute/amazon-sagemaker-ai-now-hosting-nvidia-evo-2-nim-microservices/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-amazon-sagemaker-ai-now-supports-optimiz" {
  post      = "https://aws.amazon.com/blogs/machine-learning/amazon-sagemaker-ai-now-supports-optimized-generative-ai-inference-recommendations/"
  as_of     = "2026-11-24T20:00:54Z"
  kind      = "decision-post-no-work"
  note      = "one-shot benchmark and recommendation jobs; no lasting resource"
  work      = false
}

case "decision-post-no-work-amazon-sagemaker-feature-store-introduce" {
  post      = "https://aws.amazon.com/blogs/machine-learning/amazon-sagemaker-feature-store-introduces-updaterecord-for-feature-level-writes/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "Feature Store runtime write API; no resource"
  work      = false
}

case "decision-post-no-work-amazon-sagemaker-inference-2026-launches" {
  post      = "https://aws.amazon.com/blogs/machine-learning/amazon-sagemaker-inference-2026-launches-in-review-part-2/"
  as_of     = "2026-11-20T16:06:49Z"
  kind      = "decision-post-no-work"
  note      = "roundup of earlier launches"
  work      = false
}

case "decision-post-no-work-amazon-sagemaker-inference-2026-year-to" {
  post      = "https://aws.amazon.com/blogs/machine-learning/amazon-sagemaker-inference-2026-year-to-date-launches-in-review/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "roundup of earlier launches"
  work      = false
}

case "decision-post-no-work-amazon-sagemaker-jumpstart-2026-year-to" {
  post      = "https://aws.amazon.com/blogs/machine-learning/amazon-sagemaker-jumpstart-2026-year-to-date-in-review/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "roundup of earlier launches"
  work      = false
}

case "decision-post-no-work-amazon-sqs-turns-20-two-decades-of-relia" {
  post      = "https://aws.amazon.com/blogs/aws/amazon-sqs-turns-20-two-decades-of-reliable-messaging-at-scale/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "analyst recognition or company news; no API"
  work      = false
}

case "decision-post-no-work-amazon-threat-intelligence-identifies-ph" {
  post      = "https://aws.amazon.com/blogs/security/amazon-threat-intelligence-identifies-php2shell-exploitation-prior-to-public-disclosure-in-madpot/"
  as_of     = "2026-11-20T15:32:46Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-announcing-aggregations-on-amazon-elasti" {
  post      = "https://aws.amazon.com/blogs/database/announcing-aggregations-on-amazon-elasticache/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-announcing-amazon-ec2-g7-instances-accel" {
  post      = "https://aws.amazon.com/blogs/aws/announcing-amazon-ec2-g7-instances-accelerated-by-nvidia-rtx-pro-4500-blackwell-server-edition-gpus/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance type version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-announcing-amazon-ec2-g7e-instances-acce" {
  post      = "https://aws.amazon.com/blogs/aws/announcing-amazon-ec2-g7e-instances-accelerated-by-nvidia-rtx-pro-6000-blackwell-server-edition-gpus/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-announcing-amazon-rds-for-db2-12-1-with" {
  post      = "https://aws.amazon.com/blogs/database/announcing-amazon-rds-for-db2-12-1-with-additional-community-edition/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance type version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-announcing-amazon-sagemaker-inference-fo" {
  post      = "https://aws.amazon.com/blogs/aws/announcing-amazon-sagemaker-inference-for-custom-amazon-nova-models/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-announcing-aws-for-sap-management-mcp-se" {
  post      = "https://aws.amazon.com/blogs/awsforsap/announcing-aws-for-sap-management-mcp-server-manage-your-sap-applications-on-aws-using-ai/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-announcing-aws-global-accelerator-suppor" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/announcing-aws-global-accelerator-support-in-aws-load-balancer-controller-for-kubernetes/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-announcing-embedded-chat-in-amazon-quick" {
  post      = "https://aws.amazon.com/blogs/business-intelligence/announcing-embedded-chat-in-amazon-quick-suite/"
  as_of     = "2026-11-24T20:47:37Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-announcing-general-availability-of-apach" {
  post      = "https://aws.amazon.com/blogs/big-data/announcing-general-availability-of-apache-spark-4-0-on-amazon-emr/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance type version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-announcing-instance-preference-lists-for" {
  post      = "https://aws.amazon.com/blogs/machine-learning/announcing-instance-preference-lists-for-amazon-sagemaker-ai-training-jobs/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "training job option; the provider has no training job resource"
  work      = false
}

case "decision-post-no-work-announcing-lab-maker-build-save-and-shar" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/announcing-lab-maker-build-save-and-share-create-custom-aws-labs-and-share-them-across-your-organization/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-announcing-new-ways-to-customize-models" {
  post      = "https://aws.amazon.com/blogs/machine-learning/announcing-new-ways-to-customize-models-with-sagemaker-ai-without-managing-gpus/"
  as_of     = "2026-11-20T15:34:13Z"
  kind      = "decision-post-no-work"
  note      = "training sessions are runs started from the SDK, like training jobs; no resource"
  work      = false
}

case "decision-post-no-work-announcing-openai-compatible-api-support" {
  post      = "https://aws.amazon.com/blogs/machine-learning/announcing-openai-compatible-api-support-for-amazon-sagemaker-ai-endpoints/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-announcing-six-new-idle-resource-recomme" {
  post      = "https://aws.amazon.com/blogs/aws-cloud-financial-management/announcing-six-new-idle-resource-recommendations-in-aws-compute-optimizer/"
  as_of     = "2026-11-24T18:38:06Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, or analysis feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-announcing-soci-indexed-images-for-faste" {
  post      = "https://aws.amazon.com/blogs/machine-learning/announcing-soci-indexed-images-for-faster-sagemaker-ai-jobs/"
  as_of     = "2026-11-20T15:34:13Z"
  kind      = "decision-post-no-work"
  note      = "SOCI indexing applies automatically; no job definition change"
  work      = false
}

case "decision-post-no-work-announcing-spark-connect-on-amazon-emr-o" {
  post      = "https://aws.amazon.com/blogs/big-data/announcing-spark-connect-on-amazon-emr-on-ec2-interactive-pyspark-anywhere/"
  as_of     = "2026-11-20T16:20:53Z"
  kind      = "decision-post-no-work"
  note      = "no EMR model change; Spark Connect is a client connection"
  work      = false
}

case "decision-post-no-work-announcing-spark-connect-on-amazon-emr-o-2" {
  post      = "https://aws.amazon.com/blogs/big-data/announcing-spark-connect-on-amazon-emr-on-eks/"
  as_of     = "2026-11-20T16:20:53Z"
  kind      = "decision-post-no-work"
  note      = "no EMR on EKS model change; Spark Connect is a client connection"
  work      = false
}

case "decision-post-no-work-announcing-the-agentic-catalog-experienc" {
  post      = "https://aws.amazon.com/blogs/machine-learning/announcing-the-agentic-catalog-experience-in-amazon-quick/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, or analysis feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-announcing-the-aws-digital-sovereignty-w" {
  post      = "https://aws.amazon.com/blogs/architecture/announcing-the-aws-digital-sovereignty-well-architected-lens/"
  as_of     = "2026-11-20T15:34:13Z"
  kind      = "decision-post-no-work"
  note      = "Well-Architected lens content; no new resource or argument"
  work      = false
}

case "decision-post-no-work-announcing-the-aws-sustainability-consol" {
  post      = "https://aws.amazon.com/blogs/aws/announcing-the-aws-sustainability-console-programmatic-access-configurable-csv-reports-and-scope-1-3-reporting-in-one-place/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "reporting data; no Terraform resource"
  work      = false
}

case "decision-post-no-work-announcing-the-cloud-security-alliance-o" {
  post      = "https://aws.amazon.com/blogs/security/announcing-the-cloud-security-alliance-on-aws-compliance-guide/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "compliance report or certification; no API"
  work      = false
}

case "decision-post-no-work-announcing-the-end-of-support-for-the-aw" {
  post      = "https://aws.amazon.com/blogs/containers/announcing-the-end-of-support-for-the-aws-copilot-cli/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-announcing-unused-nat-gateway-recommenda" {
  post      = "https://aws.amazon.com/blogs/aws-cloud-financial-management/announcing-unused-nat-gateway-recommendations-in-aws-compute-optimizer/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-no-work"
  note      = "recommendations or reporting; no Terraform resource"
  work      = false
}

case "decision-post-no-work-announcing-valkey-9-0-for-amazon-elastic" {
  post      = "https://aws.amazon.com/blogs/database/announcing-valkey-9-0-for-amazon-elasticache/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-announcing-valkey-9-1-for-amazon-elastic" {
  post      = "https://aws.amazon.com/blogs/database/announcing-valkey-9-1-for-amazon-elasticache/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance type version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-announcing-zone-aware-routing-in-amazon" {
  post      = "https://aws.amazon.com/blogs/containers/announcing-zone-aware-routing-in-amazon-ecs-service-connect/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-anthropic-claude-fable-5-on-aws-mythos-c" {
  post      = "https://aws.amazon.com/blogs/aws/anthropic-claude-fable-5-on-aws-mythos-class-capabilities-with-built-in-safeguards-now-available/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-apache-spark-4-0-1-preview-now-available" {
  post      = "https://aws.amazon.com/blogs/big-data/apache-spark-4-0-1-preview-now-available-on-amazon-emr-serverless/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-apache-spark-encryption-performance-impr" {
  post      = "https://aws.amazon.com/blogs/big-data/apache-spark-encryption-performance-improvement-with-amazon-emr-7-9/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-no-work"
  note      = "engine or runtime performance; no API"
  work      = false
}

case "decision-post-no-work-assess-and-migrate-storage-to-the-cloud" {
  post      = "https://aws.amazon.com/blogs/migration-and-modernization/assess-and-migrate-storage-to-the-cloud-with-aws-transform/"
  as_of     = "2026-11-20T15:32:46Z"
  kind      = "decision-post-no-work"
  note      = "AWS Transform features; the provider has no Transform resources"
  work      = false
}

case "decision-post-no-work-aurora-serverless-faster-performance-enh" {
  post      = "https://aws.amazon.com/blogs/database/aurora-serverless-faster-performance-enhanced-scaling-and-still-scales-down-to-zero/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-automate-active-directory-joins-for-elas" {
  post      = "https://aws.amazon.com/blogs/devops/automate-active-directory-joins-for-elastic-beanstalk-windows-applications/"
  as_of     = "2026-11-24T15:01:17Z"
  kind      = "decision-post-no-work"
  note      = "an Elastic Beanstalk option setting; no provider change"
  work      = false
  different = [50064, 50054]
}

case "decision-post-no-work-automate-amazon-aurora-postgresql-major" {
  post      = "https://aws.amazon.com/blogs/database/automate-amazon-aurora-postgresql-major-or-minor-version-upgrade-using-aws-systems-manager-and-amazon-ec2/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-automate-deployment-of-data-and-ai-appli" {
  post      = "https://aws.amazon.com/blogs/big-data/automate-deployment-of-data-and-ai-applications-with-amazon-sagemaker-unified-studio-ci-cd-cli/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-automate-iam-identity-center-governance" {
  post      = "https://aws.amazon.com/blogs/security/automate-iam-identity-center-governance-with-continuous-discovery-and-reporting/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-automated-reasoning-checks-rewriting-cha" {
  post      = "https://aws.amazon.com/blogs/machine-learning/automated-reasoning-checks-rewriting-chatbot-reference-implementation/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-automated-reasoning-policy-refinement-in" {
  post      = "https://aws.amazon.com/blogs/machine-learning/automated-reasoning-policy-refinement-in-amazon-bedrock/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "data plane or runtime feature; no resource"
  work      = false
}

case "decision-post-no-work-aws-achieves-sni-27017-sni-27018-and-sni" {
  post      = "https://aws.amazon.com/blogs/security/aws-achieves-sni-27017-sni-27018-and-sni-9001-certifications-for-the-aws-asia-pacific-jakarta-region/"
  as_of     = "2026-11-24T19:58:41Z"
  kind      = "decision-post-no-work"
  note      = "compliance report; no API"
  work      = false
}

case "decision-post-no-work-aws-achieves-spains-national-limited-dis" {
  post      = "https://aws.amazon.com/blogs/security/aws-achieves-spains-national-limited-distribution-difusion-limitada-and-nato-restricted-accreditation-in-the-aws-europe-spain-region/"
  as_of     = "2026-11-24T18:23:00Z"
  kind      = "decision-post-no-work"
  note      = "compliance accreditation; no API"
  work      = false
}

case "decision-post-no-work-aws-advances-to-leader-in-the-2026-idc-m" {
  post      = "https://aws.amazon.com/blogs/desktop-and-application-streaming/aws-advances-to-leader-in-the-2026-idc-marketscape-for-desktop-as-a-service-and-virtual-client-computing/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "analyst recognition or company news; no API"
  work      = false
}

case "decision-post-no-work-aws-ai-ml-scholars-is-open-for-2026-get" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/aws-ai-ml-scholars-is-open-for-2026-get-started-on-your-ai-learning-journey/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-aws-and-amazon-workspaces-recognized-as" {
  post      = "https://aws.amazon.com/blogs/desktop-and-application-streaming/aws-and-amazon-workspaces-recognized-as-a-leader-in-the-2026-gartner-magic-quadrant-for-desktop-as-a-service/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "analyst recognition or company news; no API"
  work      = false
}

case "decision-post-no-work-aws-and-amd-bring-5th-generation-amd-epy" {
  post      = "https://aws.amazon.com/blogs/database/aws-and-amd-bring-5th-generation-amd-epyc-processors-to-amazon-aurora-and-amazon-rds/"
  as_of     = "2026-11-20T15:54:16Z"
  kind      = "decision-post-no-work"
  note      = "engine or instance type version"
  work      = false
}

case "decision-post-no-work-aws-and-ducklabs-building-the-future-of" {
  post      = "https://aws.amazon.com/blogs/big-data/aws-and-ducklabs-building-the-future-of-analytics-together/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-aws-and-google-cloud-collaborate-to-simp" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/aws-and-google-cloud-collaborate-to-simplify-multicloud-networking/"
  as_of     = "2026-11-24T20:30:54Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-aws-and-microsoft-azure-collaborate-to-e" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/aws-and-microsoft-azure-collaborate-to-expand-multicloud-networking/"
  as_of     = "2026-11-20T16:20:53Z"
  kind      = "decision-post-no-work"
  note      = "no Interconnect model change; existing interconnect resources"
  work      = false
}

case "decision-post-no-work-aws-and-unc-researcher-build-a-prototype" {
  post      = "https://aws.amazon.com/blogs/publicsector/aws-and-unc-researcher-build-a-prototype-agentic-ai-tool-to-streamline-grant-funding/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-aws-announces-up-to-100-million-in-feder" {
  post      = "https://aws.amazon.com/blogs/publicsector/aws-announces-up-to-100-million-in-federal-credits-to-accelerate-innovation-for-national-security-and-scientific-missions/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-aws-anthropic-claude-on-premises-managed" {
  post      = "https://www.aboutamazon.com/news/aws/aws-anthropic-claude-on-premises-managed-agents"
  as_of     = "2026-12-03T17:06:08Z"
  kind      = "decision-post-no-work"
  note      = "partnership; AI Factories and Claude Managed Agents have no API yet"
  work      = false
}

case "decision-post-no-work-aws-at-hannover-messe-2026" {
  post      = "https://aws.amazon.com/blogs/industries/aws-at-hannover-messe-2026/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-aws-becomes-first-csp-to-complete-the-cl" {
  post      = "https://aws.amazon.com/blogs/security/aws-becomes-first-csp-to-complete-the-cloud-high-profile-assessment-with-172-services-and-features-in-scope/"
  as_of     = "2026-11-20T15:32:46Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-aws-billing-and-cost-management-dashboar" {
  post      = "https://aws.amazon.com/blogs/aws-cloud-financial-management/aws-billing-and-cost-management-dashboards-introduces-managed-dashboards-for-instant-cloud-financial-visibility/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-aws-cloudtrail-lake-import-historical-da" {
  post      = "https://aws.amazon.com/blogs/mt/aws-cloudtrail-lake-import-historical-data-to-amazon-cloudwatch/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-aws-completes-the-2026-police-assured-se" {
  post      = "https://aws.amazon.com/blogs/security/aws-completes-the-2026-police-assured-secure-facilities-pasf-audit-in-europe-london/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "compliance report or certification; no API"
  work      = false
}

case "decision-post-no-work-aws-completes-the-second-gdv-community-a" {
  post      = "https://aws.amazon.com/blogs/security/aws-completes-the-second-gdv-community-audit-with-participant-insurers-in-germany/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-aws-continuum-sets-a-new-standard-in-aut" {
  post      = "https://aws.amazon.com/blogs/security/aws-continuum-sets-a-new-standard-in-autonomous-code-security/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "product news; AWS Continuum GA has its own post"
  work      = false
}

case "decision-post-no-work-aws-designated-as-a-critical-third-party" {
  post      = "https://aws.amazon.com/blogs/security/aws-designated-as-a-critical-third-party-to-the-uk-financial-sector/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "compliance report or certification; no API"
  work      = false
}

case "decision-post-no-work-aws-european-sovereign-cloud-demonstrati" {
  post      = "https://aws.amazon.com/blogs/security/aws-european-sovereign-cloud-demonstrating-an-independent-operation/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-aws-expands-ground-station-as-a-service" {
  post      = "https://aws.amazon.com/blogs/publicsector/aws-expands-ground-station-as-a-service-partner-program-with-ksat/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-aws-expands-its-defending-digital-campai" {
  post      = "https://aws.amazon.com/blogs/publicsector/aws-expands-its-defending-digital-campaigns-offering-for-the-2026-election-cycle/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-aws-finops-agent-is-now-public-preview" {
  post      = "https://aws.amazon.com/blogs/aws-cloud-financial-management/aws-finops-agent-is-now-public-preview/"
  as_of     = "2026-11-24T18:38:06Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, or analysis feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-aws-generative-ai-essentials-new-learnin" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/aws-generative-ai-essentials-new-learning-now-available-on-coursera-and-edx/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-aws-ky3p-report-now-available-for-third" {
  post      = "https://aws.amazon.com/blogs/security/aws-ky3p-report-now-available-for-third-party-supplier-due-diligence/"
  as_of     = "2026-11-24T19:58:41Z"
  kind      = "decision-post-no-work"
  note      = "compliance report; no API"
  work      = false
}

case "decision-post-no-work-aws-lambda-durable-functions-observabili" {
  post      = "https://aws.amazon.com/blogs/compute/aws-lambda-durable-functions-observability-with-opentelemetry/"
  as_of     = "2026-11-20T16:08:15Z"
  kind      = "decision-post-no-work"
  note      = "uses existing tracing and layers; no API change"
  work      = false
}

case "decision-post-no-work-aws-marketplace-a-catalyst-for-federal-p" {
  post      = "https://aws.amazon.com/blogs/publicsector/aws-marketplace-a-catalyst-for-federal-procurement-modernization/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-aws-marketplace-a-catalyst-for-streamlin" {
  post      = "https://aws.amazon.com/blogs/publicsector/aws-marketplace-a-catalyst-for-streamlining-healthcare-operations-and-improving-administrative-efficiency/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-aws-named-a-leader-in-the-2026-gartner-m" {
  post      = "https://aws.amazon.com/blogs/containers/aws-named-a-leader-in-the-2026-gartner-magic-quadrant-for-container-management/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-aws-named-a-leader-in-the-2026-gartner-m-2" {
  post      = "https://aws.amazon.com/blogs/machine-learning/aws-named-a-leader-in-the-2026-gartner-magic-quadrant-for-contact-center-as-a-service/"
  as_of     = "2026-11-20T15:32:46Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-aws-network-firewall-now-supports-rule-h" {
  post      = "https://aws.amazon.com/blogs/security/aws-network-firewall-now-supports-rule-hit-count/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-aws-partners-with-anthropic-and-openai-t" {
  post      = "https://aws.amazon.com/blogs/security/aws-partners-with-anthropic-and-openai-to-bring-aws-continuum-into-developer-workflows/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "partner, Marketplace, or customer offering; no provider resource"
  work      = false
}

case "decision-post-no-work-aws-powering-americas-genesis-mission-fr" {
  post      = "https://aws.amazon.com/blogs/publicsector/aws-powering-americas-genesis-mission-from-day-one/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-aws-recognized-as-a-leader-in-the-forres" {
  post      = "https://aws.amazon.com/blogs/machine-learning/aws-recognized-as-a-leader-in-the-forrester-wave-ai-infrastructure-solutions-q4-2025/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-aws-reimagines-the-getting-started-exper" {
  post      = "https://aws.amazon.com/blogs/aws/aws-reimagines-the-getting-started-experience/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "console getting-started experience; no API change"
  work      = false
}

case "decision-post-no-work-aws-security-reference-architecture-a-de" {
  post      = "https://aws.amazon.com/blogs/security/aws-security-reference-architecture-a-deep-dive-into-pci-dss-compliance/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-aws-sts-simplifies-session-token-size-li" {
  post      = "https://aws.amazon.com/blogs/security/aws-sts-simplifies-session-token-size-limits-and-adds-session-token-size-monitoring/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "STS session token limits; no resource"
  work      = false
}

case "decision-post-no-work-aws-successfully-completed-its-2025-26-n" {
  post      = "https://aws.amazon.com/blogs/security/aws-successfully-completed-its-2025-26-nhs-dspt-assessment/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "compliance report or certification; no API"
  work      = false
}

case "decision-post-no-work-aws-und-ost-ostschweizer-fachhochschule" {
  post      = "https://aws.amazon.com/blogs/alps/aws-und-ost-ostschweizer-fachhochschule-innovationsfabrik-fur-die-schweizer-industrie/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-batch-write-and-discover-records-in-amaz" {
  post      = "https://aws.amazon.com/blogs/machine-learning/batch-write-and-discover-records-in-amazon-sagemaker-feature-store/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "Feature Store runtime APIs; no resource"
  work      = false
}

case "decision-post-no-work-best-practices-for-upgrading-amazon-rds" {
  post      = "https://aws.amazon.com/blogs/database/best-practices-for-upgrading-amazon-rds-for-mysql-8-0-to-8-4-with-prechecks-blue-green-and-rollback/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-better-feedback-for-building-with-agents" {
  post      = "https://aws.amazon.com/blogs/aws-insights/better-feedback-for-building-with-agents/"
  as_of     = "2026-11-20T16:06:50Z"
  kind      = "decision-post-no-work"
  note      = "SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-bridging-ai-and-biology-inside-the-aws-a" {
  post      = "https://aws.amazon.com/blogs/publicsector/bridging-ai-and-biology-inside-the-aws-and-nvidia-open-data-knowledge-graph-hackathon/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-bring-data-quality-to-your-amazon-emr-wo" {
  post      = "https://aws.amazon.com/blogs/big-data/bring-data-quality-to-your-amazon-emr-workloads-with-amazon-emr-data-quality-built-on-aws-glue-data-quality/"
  as_of     = "2026-11-20T15:34:13Z"
  kind      = "decision-post-no-work"
  note      = "Spark runtime library (emr-spark-8.1.0); no API change"
  work      = false
}

case "decision-post-no-work-bring-more-intelligence-to-everyday-work" {
  post      = "https://aws.amazon.com/blogs/machine-learning/bring-more-intelligence-to-everyday-work-with-gpt-6-sol-and-gpt-6-luna-on-amazon-bedrock/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-bring-near-astra-intelligence-to-everyda" {
  post      = "https://aws.amazon.com/blogs/machine-learning/bring-near-astra-intelligence-to-everyday-work-with-gpt-6-1-sol-on-amazon-bedrock/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-build-a-contract-compliance-search-syste" {
  post      = "https://aws.amazon.com/blogs/big-data/build-a-contract-compliance-search-system-with-amazon-opensearch/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-build-a-dynamic-streaming-data-lake-with" {
  post      = "https://aws.amazon.com/blogs/big-data/build-a-dynamic-streaming-data-lake-with-apache-iceberg-and-apache-flink/"
  as_of     = "2026-11-20T15:54:28Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-build-a-unified-semantic-layer-across-da" {
  post      = "https://aws.amazon.com/blogs/machine-learning/build-a-unified-semantic-layer-across-datasets-with-multi-dataset-topics-in-amazon-quick/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-build-a-voice-travel-concierge-with-amaz" {
  post      = "https://aws.amazon.com/blogs/machine-learning/build-a-voice-travel-concierge-with-amazon-bedrock-agentcore-managed-knowledge-base-and-nova-sonic/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-build-aws-marketplace-saas-metering-with" {
  post      = "https://aws.amazon.com/blogs/awsmarketplace/build-aws-marketplace-saas-metering-with-the-metering-agent-skill/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-build-deploy-and-harden-ai-agents-three" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/build-deploy-and-harden-ai-agents-three-new-aws-jam-experiences-now-available/"
  as_of     = "2026-11-20T15:54:16Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-build-full-stack-aws-applications-in-min" {
  post      = "https://aws.amazon.com/blogs/opensource/build-full-stack-aws-applications-in-minutes-with-ai-powered-scaffolding/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-build-long-horizon-agents-with-grok-4-7" {
  post      = "https://aws.amazon.com/blogs/machine-learning/build-long-horizon-agents-with-grok-4-7-on-amazon-bedrock/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-build-persistent-memory-for-agentic-ai-a" {
  post      = "https://aws.amazon.com/blogs/database/build-persistent-memory-for-agentic-ai-applications-with-mem0-open-source-amazon-elasticache-for-valkey-and-amazon-neptune-analytics/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-build-redundant-live-video-workflows-wit" {
  post      = "https://aws.amazon.com/blogs/media/build-redundant-live-video-workflows-with-aws-elemental-mediaconnect-router/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-build-stateful-streaming-applications-wi" {
  post      = "https://aws.amazon.com/blogs/big-data/build-stateful-streaming-applications-with-apache-spark-4-0-on-amazon-emr-serverless/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance type version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-build-with-geospatial-and-variant-types" {
  post      = "https://aws.amazon.com/blogs/big-data/build-with-geospatial-and-variant-types-in-iceberg-v3-on-aws-glue-6-0/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "engine or instance type version"
  work      = false
}

case "decision-post-no-work-build-your-presidential-ai-challenge-pro" {
  post      = "https://aws.amazon.com/blogs/publicsector/build-your-presidential-ai-challenge-project-with-partyrock/"
  as_of     = "2026-11-24T20:30:54Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-building-a-no-code-ai-app-on-amazon-auro" {
  post      = "https://aws.amazon.com/blogs/database/building-a-no-code-ai-app-on-amazon-aurora-dsql-with-agent-skills-plugins-and-mcp/"
  as_of     = "2026-11-20T16:06:49Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-building-a-voice-driven-aws-assistant-wi" {
  post      = "https://aws.amazon.com/blogs/machine-learning/building-a-voice-driven-aws-assistant-with-amazon-nova-sonic/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-building-agentic-ai-patterns-with-amazon" {
  post      = "https://aws.amazon.com/blogs/database/building-agentic-ai-patterns-with-amazon-bedrock-and-sql-server-2025-on-amazon-rds/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance type version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-building-agentic-enterprises-on-aws-usin" {
  post      = "https://aws.amazon.com/blogs/awsforsap/building-agentic-enterprises-on-aws-using-aws-for-sap-mcp-server-on-amazon-bedrock-agentcore/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-building-ai-defenses-at-scale-before-the" {
  post      = "https://aws.amazon.com/blogs/security/building-ai-defenses-at-scale-before-the-threats-emerge/"
  as_of     = "2026-11-24T19:58:41Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-building-resilient-government-workflows" {
  post      = "https://aws.amazon.com/blogs/publicsector/building-resilient-government-workflows-with-aws-lambda-durable-functions/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-built-from-the-inside-out-how-aws-profes" {
  post      = "https://aws.amazon.com/blogs/machine-learning/built-from-the-inside-out-how-aws-professional-services-became-a-frontier-team-first/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "analyst recognition or company news; no API"
  work      = false
}

case "decision-post-no-work-can-your-governance-keep-pace-with-your" {
  post      = "https://aws.amazon.com/blogs/machine-learning/can-your-governance-keep-pace-with-your-ai-ambitions-ai-risk-intelligence-in-the-agentic-era/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-celebrating-our-newest-aws-heroes-septem" {
  post      = "https://aws.amazon.com/blogs/aws/celebrating-our-newest-aws-heroes-september-2026/"
  as_of     = "2026-11-20T15:54:16Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-chinese-nexus-actors-cairn-ai-agents-fou" {
  post      = "https://aws.amazon.com/blogs/security/chinese-nexus-actors-cairn-ai-agents-found-a-zero-day-on-their-own/"
  as_of     = "2026-11-20T22:19:35Z"
  kind      = "decision-post-no-work"
  note      = "threat research; no API"
  work      = false
}

case "decision-post-no-work-claude-opus-5-5-is-now-available-on-aws" {
  post      = "https://aws.amazon.com/blogs/machine-learning/claude-opus-5-5-is-now-available-on-aws/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-cloudfront-premium-flat-rate-plan-suppor" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/cloudfront-premium-flat-rate-plan-supports-configurable-usage-allowances/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-cmmc-implementation-begins-a-new-era-for" {
  post      = "https://aws.amazon.com/blogs/publicsector/cmmc-implementation-begins-a-new-era-for-defense-contractors/"
  as_of     = "2026-11-24T19:58:41Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-configure-schedule-adherence-thresholds" {
  post      = "https://aws.amazon.com/blogs/contact-center/configure-schedule-adherence-thresholds-in-amazon-connect-to-account-for-operational-variances/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-configure-scheduling-notification-rules" {
  post      = "https://aws.amazon.com/blogs/contact-center/configure-scheduling-notification-rules-in-amazon-connect-customer/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-connect-amazon-sagemaker-unified-studio" {
  post      = "https://aws.amazon.com/blogs/big-data/connect-amazon-sagemaker-unified-studio-to-microsoft-power-bi-part-1-iam-identity-center-idc-based-domains/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-connect-amazon-sagemaker-unified-studio-2" {
  post      = "https://aws.amazon.com/blogs/big-data/connect-amazon-sagemaker-unified-studio-to-microsoft-power-bi-part-2-iam-based-domains/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-context-intelligence-for-your-data-and-a" {
  post      = "https://aws.amazon.com/blogs/machine-learning/context-intelligence-for-your-data-and-ai-agents-at-scale/"
  as_of     = "2026-11-24T18:38:06Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, or analysis feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-continuing-to-support-flexibility-and-co" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/continuing-to-support-flexibility-and-control-for-uk-customers/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-convert-cloud-native-code-from-azure-to" {
  post      = "https://aws.amazon.com/blogs/dotnet/convert-cloud-native-code-from-azure-to-aws-with-aws-transform/"
  as_of     = "2026-11-20T15:32:46Z"
  kind      = "decision-post-no-work"
  note      = "AWS Transform features; the provider has no Transform resources"
  work      = false
}

case "decision-post-no-work-converting-an-rds-for-sql-server-instanc" {
  post      = "https://aws.amazon.com/blogs/database/converting-an-rds-for-sql-server-instance-from-license-included-to-bring-your-own-media-byom/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-create-rich-custom-tooltips-in-amazon-qu" {
  post      = "https://aws.amazon.com/blogs/machine-learning/create-rich-custom-tooltips-in-amazon-quick-sight/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-cryptomining-campaign-targeting-amazon-e" {
  post      = "https://aws.amazon.com/blogs/security/cryptomining-campaign-targeting-amazon-ec2-and-amazon-ecs/"
  as_of     = "2026-11-24T20:30:54Z"
  kind      = "decision-post-no-work"
  note      = "threat research post; no new configuration"
  work      = false
}

case "decision-post-no-work-custom-os-installation-now-available-on" {
  post      = "https://aws.amazon.com/blogs/machine-learning/custom-os-installation-now-available-on-aws-deepracer-devices/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "console, tool, or SDK feature; no API"
  work      = false
}

case "decision-post-no-work-cut-self-hosted-llm-cost-and-latency-wit" {
  post      = "https://aws.amazon.com/blogs/machine-learning/cut-self-hosted-llm-cost-and-latency-with-the-distributed-kv-caching-agent-skill/"
  as_of     = "2026-11-21T01:22:47Z"
  kind      = "decision-post-no-work"
  note      = "coding-agent skill; no ElastiCache API change"
  work      = false
}

case "decision-post-no-work-deepgram-enhances-amazon-sagemaker-ai-su" {
  post      = "https://aws.amazon.com/blogs/machine-learning/deepgram-enhances-amazon-sagemaker-ai-support-with-aws-iam-temporary-delegation/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "partner, Marketplace, or customer offering; no provider resource"
  work      = false
}

case "decision-post-no-work-deploy-and-evaluate-models-with-amazon-s" {
  post      = "https://aws.amazon.com/blogs/machine-learning/deploy-and-evaluate-models-with-amazon-sagemaker-jumpstart/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-deploy-opentelemetry-gateway-on-aws-moni" {
  post      = "https://aws.amazon.com/blogs/mt/deploy-opentelemetry-gateway-on-aws-monitoring-your-observability-pipeline/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-deploying-kimi-k3-on-amazon-sagemaker-hy" {
  post      = "https://aws.amazon.com/blogs/machine-learning/deploying-kimi-k3-on-amazon-sagemaker-hyperpod-and-amazon-eks/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-detecting-fraud-patterns-across-snowflak" {
  post      = "https://aws.amazon.com/blogs/big-data/detecting-fraud-patterns-across-snowflake-and-aws-using-sagemaker-data-agent/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-detecting-silent-agent-failures-with-ama" {
  post      = "https://aws.amazon.com/blogs/machine-learning/detecting-silent-agent-failures-with-amazon-bedrock-agentcore-optimization/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, or analysis feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-developers-can-now-access-sagemaker-stud" {
  post      = "https://aws.amazon.com/blogs/machine-learning/developers-can-now-access-sagemaker-studio-through-the-new-aws-experience/"
  as_of     = "2026-11-20T15:34:13Z"
  kind      = "decision-post-no-work"
  note      = "console sign-up experience; no API change"
  work      = false
}

case "decision-post-no-work-diagnose-amazon-aurora-mysql-performance" {
  post      = "https://aws.amazon.com/blogs/database/diagnose-amazon-aurora-mysql-performance-using-cloudwatch-database-insights/"
  as_of     = "2026-11-20T16:06:50Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-disaggregated-prefill-and-decode-for-llm" {
  post      = "https://aws.amazon.com/blogs/machine-learning/disaggregated-prefill-and-decode-for-llm-inference-on-sagemaker-hyperpod/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, or analysis feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-discover-and-migrate-microsoft-hyper-v-w" {
  post      = "https://aws.amazon.com/blogs/migration-and-modernization/discover-and-migrate-microsoft-hyper-v-workloads-with-aws-transform/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "AWS Transform features; the provider has no Transform resources"
  work      = false
}

case "decision-post-no-work-domain-and-publish-date-filters-for-web" {
  post      = "https://aws.amazon.com/blogs/machine-learning/domain-and-publish-date-filters-for-web-search-on-agentcore/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-efficiently-serve-dozens-of-fine-tuned-m" {
  post      = "https://aws.amazon.com/blogs/machine-learning/efficiently-serve-dozens-of-fine-tuned-models-with-vllm-on-amazon-sagemaker-ai-and-amazon-bedrock/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-enable-cross-region-fine-grained-data-ac" {
  post      = "https://aws.amazon.com/blogs/big-data/enable-cross-region-fine-grained-data-access-with-aws-lake-formation-and-trusted-identity-propagation/"
  as_of     = "2026-11-20T16:20:53Z"
  kind      = "decision-post-no-work"
  note      = "cross-Region trusted identity propagation works without configuration; no API change found"
  work      = false
}

case "decision-post-no-work-enable-self-managed-ad-kerberos-authenti" {
  post      = "https://aws.amazon.com/blogs/database/enable-self-managed-ad-kerberos-authentication-with-amazon-rds-for-db2/"
  as_of     = "2026-11-24T18:38:06Z"
  kind      = "decision-post-no-work"
  note      = "how-to guide; no new API"
  work      = false
}

case "decision-post-no-work-enabling-ai-sovereignty-on-aws" {
  post      = "https://aws.amazon.com/blogs/security/enabling-ai-sovereignty-on-aws/"
  as_of     = "2026-11-24T19:58:41Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-enabling-mandatory-purchase-orders-and-c" {
  post      = "https://aws.amazon.com/blogs/awsmarketplace/enabling-mandatory-purchase-orders-and-custom-guidance-in-aws-marketplace/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "partner, Marketplace, or customer offering; no provider resource"
  work      = false
}

case "decision-post-no-work-enabling-remote-macos-development-with-a" {
  post      = "https://aws.amazon.com/blogs/desktop-and-application-streaming/enabling-remote-macos-development-with-amazon-ec2-mac-and-amazon-dcv/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-enhance-agreement-notifications-in-aws-m" {
  post      = "https://aws.amazon.com/blogs/awsmarketplace/enhance-agreement-notifications-in-aws-marketplace-with-amazon-eventbridge/"
  as_of     = "2026-11-24T20:30:54Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-enhance-email-security-using-vpc-endpoin" {
  post      = "https://aws.amazon.com/blogs/messaging-and-targeting/enhance-email-security-using-vpc-endpoints-with-amazon-ses-manager/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-enhance-sap-operations-with-new-aws-syst" {
  post      = "https://aws.amazon.com/blogs/awsforsap/enhance-sap-operations-with-new-aws-systems-manager-for-sap-features-extended-configuration-management-ai-assisted-operations-and-scheduling/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-enhanced-access-denied-error-messages-wi" {
  post      = "https://aws.amazon.com/blogs/security/enhanced-access-denied-error-messages-with-policy-arns/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-enhanced-performance-for-amazon-bedrock" {
  post      = "https://aws.amazon.com/blogs/machine-learning/enhanced-performance-for-amazon-bedrock-custom-model-import/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-no-work"
  note      = "engine or runtime performance; no API"
  work      = false
}

case "decision-post-no-work-enhanced-search-for-amazon-elasticache" {
  post      = "https://aws.amazon.com/blogs/database/enhanced-search-for-amazon-elasticache/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-enhancing-network-observability-with-new" {
  post      = "https://aws.amazon.com/blogs/compute/enhancing-network-observability-with-new-aws-outposts-racks-lag-metrics/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-evaluate-any-agent-framework-with-amazon" {
  post      = "https://aws.amazon.com/blogs/machine-learning/evaluate-any-agent-framework-with-amazon-bedrock-agentcore-evaluations/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-evaluate-generative-ai-models-with-an-am" {
  post      = "https://aws.amazon.com/blogs/machine-learning/evaluate-generative-ai-models-with-an-amazon-nova-rubric-based-llm-judge-on-amazon-sagemaker-ai-part-2/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-evaluate-skill-equipped-agents-with-stra" {
  post      = "https://aws.amazon.com/blogs/machine-learning/evaluate-skill-equipped-agents-with-strands-evals-and-amazon-bedrock-agentcore/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-evaluating-generative-ai-models-with-ama" {
  post      = "https://aws.amazon.com/blogs/machine-learning/evaluating-generative-ai-models-with-amazon-nova-llm-as-a-judge-on-amazon-sagemaker-ai/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-event-driven-pipeline-orchestration-with" {
  post      = "https://aws.amazon.com/blogs/big-data/event-driven-pipeline-orchestration-with-amazon-mwaa-and-airflow-3-0/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-every-team-is-a-data-team-bring-amazon-r" {
  post      = "https://aws.amazon.com/blogs/big-data/every-team-is-a-data-team-bring-amazon-redshift-analytics-to-chatgpt-work/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-expanding-amazons-supply-chain-capabilit" {
  post      = "https://aws.amazon.com/blogs/awsforsap/expanding-amazons-supply-chain-capabilities-for-sap-customers-multi-channel-fulfillment-accelerator/"
  as_of     = "2026-11-20T15:32:46Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-explore-aws-transform-through-interactiv" {
  post      = "https://aws.amazon.com/blogs/migration-and-modernization/explore-aws-transform-through-interactive-demos/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "AWS Transform features; the provider has no Transform resources"
  work      = false
}

case "decision-post-no-work-exploring-optimize-cpu-feature-on-amazon" {
  post      = "https://aws.amazon.com/blogs/database/exploring-optimize-cpu-feature-on-amazon-rds-for-sql-server/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-export-amazon-simpledb-domain-data-to-am" {
  post      = "https://aws.amazon.com/blogs/database/export-amazon-simpledb-domain-data-to-amazon-s3/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "one-shot export job; no lasting resource"
  work      = false
}

case "decision-post-no-work-extend-amazon-inspector-sbom-generator-w" {
  post      = "https://aws.amazon.com/blogs/security/extend-amazon-inspector-sbom-generator-with-plugins/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "console, tool, or SDK feature; no API"
  work      = false
}

case "decision-post-no-work-extending-amazon-ecs-express-mode-to-bui" {
  post      = "https://aws.amazon.com/blogs/containers/extending-amazon-ecs-express-mode-to-build-an-optimal-container-environment/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-fail-back-from-amazon-rds-for-db2-to-on" {
  post      = "https://aws.amazon.com/blogs/database/fail-back-from-amazon-rds-for-db2-to-on-premises-aix-db2-using-dms/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-fast-track-ism-ready-cloud-environments" {
  post      = "https://aws.amazon.com/blogs/security/fast-track-ism-ready-cloud-environments-and-irap-assessments-with-landing-zone-accelerator-on-aws/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-faster-scaling-for-aurora-serverless-to" {
  post      = "https://aws.amazon.com/blogs/database/faster-scaling-for-aurora-serverless-to-support-agentic-ai-and-other-spiky-workloads/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "pricing or billing change; no API"
  work      = false
}

case "decision-post-no-work-features-and-workflows-with-amazon-times" {
  post      = "https://aws.amazon.com/blogs/database/features-and-workflows-with-amazon-timestream-for-influxdb-3/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-filter-catalog-assets-using-custom-metad" {
  post      = "https://aws.amazon.com/blogs/big-data/filter-catalog-assets-using-custom-metadata-search-filters-in-amazon-sagemaker-unified-studio/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-fine-tune-nvidia-nemotron-3-models-with" {
  post      = "https://aws.amazon.com/blogs/machine-learning/fine-tune-nvidia-nemotron-3-models-with-amazon-sagemaker-ai-serverless-model-customization/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-free-network-bandwidth-amazon-gamelift-s" {
  post      = "https://aws.amazon.com/blogs/gametech/free-network-bandwidth-amazon-gamelift-servers-is-here-yes-really/"
  as_of     = "2026-11-24T18:29:13Z"
  kind      = "decision-post-no-work"
  note      = "pricing or billing change; no API"
  work      = false
}

case "decision-post-no-work-from-2-weeks-to-2-minutes-amazon-cognito" {
  post      = "https://aws.amazon.com/blogs/security/from-2-weeks-to-2-minutes-amazon-cognito-launches-provisioned-limits-for-self-service-rate-limit-management/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-from-ai-agent-prototype-to-product-lesso" {
  post      = "https://aws.amazon.com/blogs/devops/from-ai-agent-prototype-to-product-lessons-from-building-aws-devops-agent/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-from-data-lake-to-ai-ready-analytics-int" {
  post      = "https://aws.amazon.com/blogs/machine-learning/from-data-lake-to-ai-ready-analytics-introducing-direct-query-with-s3-tables-in-amazon-quick/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-from-hugging-face-to-amazon-sagemaker-st" {
  post      = "https://aws.amazon.com/blogs/machine-learning/from-hugging-face-to-amazon-sagemaker-studio-in-one-click-2/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "console, tool, or SDK feature; no API"
  work      = false
}

case "decision-post-no-work-from-siloed-data-to-unified-insights-cro" {
  post      = "https://aws.amazon.com/blogs/machine-learning/from-siloed-data-to-unified-insights-cross-account-athena-access-for-amazon-quick/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-frozen-package-management-for-air-gapped" {
  post      = "https://aws.amazon.com/blogs/compute/frozen-package-management-for-air-gapped-rhel-family-amis/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-gain-visibility-into-ddos-attacks-with-f" {
  post      = "https://aws.amazon.com/blogs/security/gain-visibility-into-ddos-attacks-with-flow-logs-in-aws-shield-advanced/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-game-on-aws-takes-over-city-view-at-metr" {
  post      = "https://aws.amazon.com/blogs/gametech/game-on-aws-takes-over-city-view-at-metreon-for-gdc-2026/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-generate-dashboards-from-natural-languag" {
  post      = "https://aws.amazon.com/blogs/machine-learning/generate-dashboards-from-natural-language-prompts-in-amazon-quick/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-generate-unit-tests-for-your-modernized" {
  post      = "https://aws.amazon.com/blogs/dotnet/generate-unit-tests-for-your-modernized-code-with-aws-transform-for-net/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "AWS Transform features; the provider has no Transform resources"
  work      = false
}

case "decision-post-no-work-get-back-hours-every-day-with-autonomous" {
  post      = "https://aws.amazon.com/blogs/machine-learning/get-back-hours-every-day-with-autonomous-agents-in-amazon-quick/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-get-started-with-aws-lambda-snapstart-fo" {
  post      = "https://aws.amazon.com/blogs/compute/get-started-with-aws-lambda-snapstart-for-container-images/"
  as_of     = "2026-11-20T15:34:13Z"
  kind      = "decision-post-no-work"
  note      = "existing snap_start argument; the provider does not restrict it by package type"
  work      = false
}

case "decision-post-no-work-get-started-with-openai-gpt-5-5-gpt-5-4" {
  post      = "https://aws.amazon.com/blogs/aws/get-started-with-openai-gpt-5-5-gpt-5-4-models-and-codex-on-amazon-bedrock/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-get-started-with-openai-gpt-5-6-sol-terr" {
  post      = "https://aws.amazon.com/blogs/machine-learning/get-started-with-openai-gpt-5-6-sol-terra-and-luna-on-amazon-bedrock/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-get-to-your-first-working-agent-in-minut" {
  post      = "https://aws.amazon.com/blogs/machine-learning/get-to-your-first-working-agent-in-minutes-announcing-new-features-in-amazon-bedrock-agentcore/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-getting-started-with-amazon-ses-agent-sk" {
  post      = "https://aws.amazon.com/blogs/messaging-and-targeting/getting-started-with-amazon-ses-agent-skills-for-ai-assisted-email-development/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-getting-started-with-web-answer-on-amazo" {
  post      = "https://aws.amazon.com/blogs/machine-learning/getting-started-with-web-answer-on-amazon-bedrock-agentcore/"
  as_of     = "2026-11-20T16:06:50Z"
  kind      = "decision-post-no-work"
  note      = "API call with no resources to create"
  work      = false
}

case "decision-post-no-work-govern-models-with-mlflow-and-amazon-sag" {
  post      = "https://aws.amazon.com/blogs/machine-learning/govern-models-with-mlflow-and-amazon-sagemaker-ai-model-registry-sync-part-1/"
  as_of     = "2026-11-20T16:20:53Z"
  kind      = "decision-post-no-work"
  note      = "existing model_registration_mode on aws_sagemaker_mlflow_app"
  work      = false
}

case "decision-post-no-work-govern-models-with-mlflow-and-amazon-sag-2" {
  post      = "https://aws.amazon.com/blogs/machine-learning/govern-models-with-mlflow-and-amazon-sagemaker-ai-model-registry-sync-part-2/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-gpu-accelerated-apache-spark-with-amazon" {
  post      = "https://aws.amazon.com/blogs/big-data/gpu-accelerated-apache-spark-with-amazon-emr-and-nvidia-rtx-pro-4500-on-amazon-ec2-g7-instances-runs-up-to-3-7x-faster/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "engine or instance type version"
  work      = false
}

case "decision-post-no-work-grok-4-7-is-now-available-on-amazon-bedr" {
  post      = "https://aws.amazon.com/blogs/machine-learning/grok-4-7-is-now-available-on-amazon-bedrock/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-guide-your-amazon-aurora-mysql-migration" {
  post      = "https://aws.amazon.com/blogs/database/guide-your-amazon-aurora-mysql-migration-with-kiro-powers/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-hands-on-with-aws-new-lab-series-launche" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/hands-on-with-aws-new-lab-series-launches-on-coursera/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-happy-20th-birthday-amazon-ec2" {
  post      = "https://aws.amazon.com/blogs/aws/happy-20th-birthday-amazon-ec2/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-hipaa-security-rule-on-aws-technical-saf" {
  post      = "https://aws.amazon.com/blogs/security/hipaa-security-rule-on-aws-technical-safeguards-implementation-and-readiness-guidance/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "compliance report or certification; no API"
  work      = false
}

case "decision-post-no-work-how-autonomous-ai-agents-built-aws-emula" {
  post      = "https://www.aboutamazon.com/news/aws/how-autonomous-ai-agents-built-aws-emulator"
  as_of     = "2026-12-03T17:06:08Z"
  kind      = "decision-post-no-work"
  note      = "local emulator tool; engineering story"
  work      = false
}

case "decision-post-no-work-how-aws-delivers-generative-ai-to-the-pu" {
  post      = "https://aws.amazon.com/blogs/machine-learning/how-aws-delivers-generative-ai-to-the-public-sector-in-weeks-not-years/"
  as_of     = "2026-11-24T20:30:54Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-how-aws-estimates-embodied-emissions-of" {
  post      = "https://aws.amazon.com/blogs/infrastructure-sustainability/how-aws-estimates-embodied-emissions-of-it-hardware-the-science-and-technology-behind-the-latest-customer-carbon-footprint-methodology/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-how-publishers-can-prepare-their-content" {
  post      = "https://aws.amazon.com/blogs/industries/how-publishers-can-prepare-their-content-for-ai-monetization-on-aws/"
  as_of     = "2026-11-20T22:19:35Z"
  kind      = "decision-post-no-work"
  note      = "industry guidance; no API"
  work      = false
}

case "decision-post-no-work-how-to-migrate-from-amazon-cloudsearch-t" {
  post      = "https://aws.amazon.com/blogs/big-data/how-to-migrate-from-amazon-cloudsearch-to-amazon-opensearch-serverless/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-how-to-secure-communications-beyond-encr" {
  post      = "https://aws.amazon.com/blogs/publicsector/how-to-secure-communications-beyond-encryption-with-aws-wickr/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-how-to-use-amazon-aurora-dsql-audit-logs" {
  post      = "https://aws.amazon.com/blogs/database/how-to-use-amazon-aurora-dsql-audit-logs/"
  as_of     = "2026-11-20T16:08:15Z"
  kind      = "decision-post-no-work"
  note      = "audit settings are set with SQL; no API change"
  work      = false
}

case "decision-post-no-work-how-to-use-the-secrets-store-csi-driver" {
  post      = "https://aws.amazon.com/blogs/security/how-to-use-the-secrets-store-csi-driver-provider-amazon-eks-add-on-with-secrets-manager/"
  as_of     = "2026-11-24T20:47:37Z"
  kind      = "decision-post-no-work"
  note      = "EKS add-on name is free-form; no code change"
  work      = false
}

case "decision-post-no-work-iam-identity-center-now-supports-ipv6" {
  post      = "https://aws.amazon.com/blogs/security/iam-identity-center-now-supports-ipv6/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-iam-policy-autopilot-an-open-source-tool" {
  post      = "https://aws.amazon.com/blogs/security/iam-policy-autopilot-an-open-source-tool-that-brings-iam-policy-expertise-to-builders-and-ai-coding-assistants/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-ibm-cloudability-on-aws-new-features-roa" {
  post      = "https://aws.amazon.com/blogs/ibm-redhat/ibm-cloudability-on-aws-new-features-roadmap-video-series-summary-august-2026/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "partner, Marketplace, or customer offering; no provider resource"
  work      = false
}

case "decision-post-no-work-improve-operational-visibility-for-infer" {
  post      = "https://aws.amazon.com/blogs/machine-learning/improve-operational-visibility-for-inference-workloads-on-amazon-bedrock-with-new-cloudwatch-metrics-for-ttft-and-estimated-quota-consumption/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-improve-your-ai-skills-new-aws-learning" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/improve-your-ai-skills-new-aws-learning-paths-on-jetbrains/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-improving-hcls-ai-reasoning-with-open-so" {
  post      = "https://aws.amazon.com/blogs/machine-learning/improving-hcls-ai-reasoning-with-open-source-agent-skills/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-improving-lambda-function-latency-with-s" {
  post      = "https://aws.amazon.com/blogs/compute/improving-lambda-function-latency-with-scalable-network-bandwidth/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "applies automatically to functions with 2 GB or more; no API change"
  work      = false
}

case "decision-post-no-work-in-the-works-aws-builder-lofts-in-berlin" {
  post      = "https://aws.amazon.com/blogs/aws/in-the-works-aws-builder-lofts-in-berlin-hyderabad-and-sao-paulo/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "analyst recognition or company news; no API"
  work      = false
}

case "decision-post-no-work-infrastructure-migrations-cleared-for-ta" {
  post      = "https://aws.amazon.com/blogs/publicsector/infrastructure-migrations-cleared-for-takeoff-aws-transform-and-outposts-expand-into-aws-govcloud-us/"
  as_of     = "2026-11-20T15:32:46Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-inside-amazon-connect-talent-the-science" {
  post      = "https://aws.amazon.com/blogs/machine-learning/inside-amazon-connect-talent-the-science-of-structured-ai-interviews/"
  as_of     = "2026-11-20T16:06:49Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-integrate-amazon-redshift-and-iam-identi" {
  post      = "https://aws.amazon.com/blogs/big-data/integrate-amazon-redshift-and-iam-identity-center-with-enhanced-vpc-routing/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "uses existing interface VPC endpoints and Identity Center resources"
  work      = false
}

case "decision-post-no-work-integrating-amazon-fsx-for-netapp-ontap" {
  post      = "https://aws.amazon.com/blogs/storage/integrating-amazon-fsx-for-netapp-ontap-and-amazon-fsx-for-windows-file-server-with-microsoft-entra-id/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-introducing-abap-accelerator-for-ai-assi" {
  post      = "https://aws.amazon.com/blogs/awsforsap/introducing-abap-accelerator-for-ai-assisted-development/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-introducing-agent-quality-optimization-i" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-agent-quality-optimization-in-agentcore-now-in-preview/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-introducing-ai-powered-cost-analysis-in" {
  post      = "https://aws.amazon.com/blogs/aws-cloud-financial-management/introducing-ai-powered-cost-analysis-in-aws-cost-explorer/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-introducing-ai-powered-cost-investigatio" {
  post      = "https://aws.amazon.com/blogs/aws-cloud-financial-management/introducing-ai-powered-cost-investigations-for-cost-anomalies/"
  as_of     = "2026-11-24T18:38:06Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, or analysis feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-introducing-ai-traffic-analysis-dashboar" {
  post      = "https://aws.amazon.com/blogs/security/introducing-ai-traffic-analysis-dashboards-for-aws-waf/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-introducing-amazon-aurora-powers-for-kir" {
  post      = "https://aws.amazon.com/blogs/database/introducing-amazon-aurora-powers-for-kiro/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-introducing-amazon-emr-serverless-flex-r" {
  post      = "https://aws.amazon.com/blogs/big-data/introducing-amazon-emr-serverless-flex-run-non-urgent-spark-jobs-at-a-discount/"
  as_of     = "2026-11-20T15:08:52Z"
  kind      = "decision-post-no-work"
  note      = "Flex is a StartJobRun option; no resource"
  work      = false
}

case "decision-post-no-work-introducing-amazon-msk-express-broker-po" {
  post      = "https://aws.amazon.com/blogs/big-data/introducing-amazon-msk-express-broker-power-for-kiro/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-introducing-amazon-nova-forge-build-your" {
  post      = "https://aws.amazon.com/blogs/aws/introducing-amazon-nova-forge-build-your-own-frontier-models-using-nova/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-introducing-amazon-sagemaker-hyperpod-in" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-amazon-sagemaker-hyperpod-inference-gateway/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "Kubernetes add-on on EKS (aws_eks_addon); no new resource"
  work      = false
}

case "decision-post-no-work-introducing-anthropic-models-on-amazon-b" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-anthropic-models-on-amazon-bedrock-for-in-region-inference-in-seoul-and-singapore/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-introducing-apache-spark-connect-support" {
  post      = "https://aws.amazon.com/blogs/big-data/introducing-apache-spark-connect-support-in-aws-glue-interactive-sessions/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "data plane or runtime feature; no resource"
  work      = false
}

case "decision-post-no-work-introducing-apache-spark-troubleshooting" {
  post      = "https://aws.amazon.com/blogs/big-data/introducing-apache-spark-troubleshooting-agent-for-amazon-emr-on-eks/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, or analysis feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-introducing-apache-spark-upgrade-agent-f" {
  post      = "https://aws.amazon.com/blogs/big-data/introducing-apache-spark-upgrade-agent-for-amazon-emr/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-introducing-aws-certified-ai-business-st" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/introducing-aws-certified-ai-business-strategist-built-for-the-people-who-scale-ai/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-introducing-aws-glue-5-1-for-apache-spar" {
  post      = "https://aws.amazon.com/blogs/big-data/introducing-aws-glue-5-1-for-apache-spark/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-introducing-aws-glue-6-0-for-apache-spar" {
  post      = "https://aws.amazon.com/blogs/big-data/introducing-aws-glue-6-0-for-apache-spark/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "engine or instance type version"
  work      = false
}

case "decision-post-no-work-introducing-aws-iot-cores-direct-messagi" {
  post      = "https://aws.amazon.com/blogs/iot/introducing-aws-iot-cores-direct-messaging-lower-cost-server-to-device-communication-with-better-observability/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "data plane or runtime feature; no resource"
  work      = false
}

case "decision-post-no-work-introducing-aws-simulearn-learning-plan" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/introducing-aws-simulearn-learning-plan-badges-verifiable-proof-of-hands-on-cloud-skills/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "training or certification program; no API"
  work      = false
}

case "decision-post-no-work-introducing-aws-waf-simplified-pricing" {
  post      = "https://aws.amazon.com/blogs/security/introducing-aws-waf-simplified-pricing/"
  as_of     = "2026-11-23T23:28:53Z"
  kind      = "decision-post-no-work"
  note      = "pricing change; no API"
  work      = false
}

case "decision-post-no-work-introducing-bidirectional-streaming-for" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-bidirectional-streaming-for-real-time-inference-on-amazon-sagemaker-ai/"
  as_of     = "2026-11-24T20:47:37Z"
  kind      = "decision-post-no-work"
  note      = "runtime or inference feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-introducing-catalog-federation-for-apach" {
  post      = "https://aws.amazon.com/blogs/big-data/introducing-catalog-federation-for-apache-iceberg-tables-in-the-aws-glue-data-catalog/"
  as_of     = "2026-11-24T20:47:37Z"
  kind      = "decision-post-no-work"
  note      = "already supported by aws_glue_catalog federated_catalog"
  work      = false
}

case "decision-post-no-work-introducing-claude-apps-gateway-for-aws" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-claude-apps-gateway-for-aws/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "partner, Marketplace, or customer offering; no provider resource"
  work      = false
}

case "decision-post-no-work-introducing-claude-fable-5-1-on-aws" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-claude-fable-5-1-on-aws/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-introducing-claude-haiku-5-5-on-aws" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-claude-haiku-5-5-on-aws/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-introducing-claude-opus-5-on-aws-anthrop" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-claude-opus-5-on-aws-anthropics-most-capable-opus-model/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-introducing-claude-sonnet-5-5-on-aws" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-claude-sonnet-5-5-on-aws/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-introducing-claude-sonnet-5-on-aws-anthr" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-claude-sonnet-5-on-aws-anthropics-most-capable-sonnet-model/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-introducing-cloudwatch-metrics-for-aws-d" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/introducing-cloudwatch-metrics-for-aws-direct-connect-virtual-interface-bgp-health-and-prefix-count/"
  as_of     = "2026-11-24T20:13:44Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-introducing-container-caching-in-amazon" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-container-caching-in-amazon-sagemaker-ai-for-faster-model-scaling/"
  as_of     = "2026-11-24T18:38:06Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, or analysis feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-introducing-contests-and-tournaments-new" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/introducing-contests-and-tournaments-new-ways-to-practice-and-compete-in-aws-card-clash/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-introducing-cross-region-inference-for-o" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-cross-region-inference-for-openai-gpt-5-6-models-on-amazon-bedrock/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-introducing-dataset-qa-expanding-natural" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-dataset-qa-expanding-natural-language-querying-for-structured-datasets-in-amazon-quick/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-introducing-disaggregated-inference-on-a" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-disaggregated-inference-on-aws-powered-by-llm-d/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-introducing-ec2-ami-tag-sharing-share-ec" {
  post      = "https://aws.amazon.com/blogs/compute/introducing-ec2-ami-tag-sharing-share-ec2-tags-across-aws-accounts/"
  as_of     = "2026-11-20T15:34:13Z"
  kind      = "decision-post-no-work"
  note      = "tags with the ec2:SharedTag/ prefix; existing tags arguments"
  work      = false
}

case "decision-post-no-work-introducing-explicit-prompt-caching-for" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-explicit-prompt-caching-for-openai-gpt-5-6-models-on-amazon-bedrock/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-introducing-extenddb-an-open-source-dyna" {
  post      = "https://aws.amazon.com/blogs/database/introducing-extenddb-an-open-source-dynamodb-compatible-adapter-with-pluggable-storage-backends/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-introducing-gemma-4-models-on-amazon-bed" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-gemma-4-models-on-amazon-bedrock/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-introducing-glm-5-3-on-amazon-bedrock" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-glm-5-3-on-amazon-bedrock/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-introducing-grok-on-amazon-bedrock" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-grok-on-amazon-bedrock/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-introducing-guidelines-for-network-scann" {
  post      = "https://aws.amazon.com/blogs/security/introducing-guidelines-for-network-scanning/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-no-work"
  note      = "roundup or company news; no API"
  work      = false
}

case "decision-post-no-work-introducing-infinity-a-runtime-for-extre" {
  post      = "https://aws.amazon.com/blogs/opensource/introducing-infinity-a-runtime-for-extreme-agent-concurrency/"
  as_of     = "2026-11-20T15:34:13Z"
  kind      = "decision-post-no-work"
  note      = "open source runtime; SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-introducing-intelligent-cost-explanation" {
  post      = "https://aws.amazon.com/blogs/aws-cloud-financial-management/introducing-intelligent-cost-explanations-in-aws-cost-explorer/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "console, tool, or SDK feature; no API"
  work      = false
}

case "decision-post-no-work-introducing-kimi-k3-on-amazon-bedrock" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-kimi-k3-on-amazon-bedrock/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-introducing-kiro-and-mcp-tools-for-sql-s" {
  post      = "https://aws.amazon.com/blogs/modernizing-with-aws/introducing-kiro-and-mcp-tools-for-sql-server-professionals/"
  as_of     = "2026-11-24T20:47:37Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-introducing-knfsd-file-cache-extending-y" {
  post      = "https://aws.amazon.com/blogs/media/introducing-knfsd-file-cache-extending-your-nfs-storage-into-the-cloud/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "console, tool, or SDK feature; no API"
  work      = false
}

case "decision-post-no-work-introducing-mobile-layout-for-amazon-qui" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-mobile-layout-for-amazon-quick-dashboards/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-introducing-multimodal-retrieval-for-ama" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-multimodal-retrieval-for-amazon-bedrock-knowledge-bases/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-introducing-native-histogram-support-in" {
  post      = "https://aws.amazon.com/blogs/mt/introducing-native-histogram-support-in-amazon-managed-service-for-prometheus/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-introducing-new-ray-capabilities-on-sage" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-new-ray-capabilities-on-sagemaker-hyperpod/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "Ray on the HyperPod EKS cluster; no resource"
  work      = false
}

case "decision-post-no-work-introducing-openai-models-on-amazon-bedr" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-openai-models-on-amazon-bedrock-for-in-country-inferencing-in-india/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-introducing-openclaw-on-amazon-lightsail" {
  post      = "https://aws.amazon.com/blogs/aws/introducing-openclaw-on-amazon-lightsail-to-run-your-autonomous-private-ai-agents/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-introducing-os-level-actions-in-amazon-b" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-os-level-actions-in-amazon-bedrock-agentcore-browser/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-introducing-pizza-bot-an-open-source-inb" {
  post      = "https://aws.amazon.com/blogs/opensource/introducing-pizza-bot-an-open-source-inbox-for-ai-agents-that-work-in-the-background/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "open source SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-introducing-public-preview-runtimes-on-a" {
  post      = "https://aws.amazon.com/blogs/compute/introducing-public-preview-runtimes-on-aws-lambda-starting-with-node-js-26-and-python-3-15/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "runtime enum validated with the SDK type; no code change"
  work      = false
}

case "decision-post-no-work-introducing-self-paced-trivia-and-polls" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/introducing-self-paced-trivia-and-polls-new-ways-to-compete-and-connect-in-aws-skill-builder-trivia/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "training or certification program; no API"
  work      = false
}

case "decision-post-no-work-introducing-soci-indexing-for-amazon-sag" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-soci-indexing-for-amazon-sagemaker-studio-faster-container-startup-times-for-ai-ml-workloads/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-introducing-strands-box-ai-agent-sandbox" {
  post      = "https://aws.amazon.com/blogs/opensource/introducing-strands-box-ai-agent-sandboxes-powered-by-dogwood/"
  as_of     = "2026-11-20T15:34:13Z"
  kind      = "decision-post-no-work"
  note      = "open source SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-introducing-strands-dynamodb-storage-dur" {
  post      = "https://aws.amazon.com/blogs/database/introducing-strands-dynamodb-storage-durable-agent-storage-for-the-strands-agents-sdk/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-introducing-target-coverage-in-savings-p" {
  post      = "https://aws.amazon.com/blogs/aws-cloud-financial-management/introducing-target-coverage-in-savings-plans-purchase-analyzer/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "console, tool, or SDK feature; no API"
  work      = false
}

case "decision-post-no-work-introducing-the-aws-credits-detail-page" {
  post      = "https://aws.amazon.com/blogs/aws-cloud-financial-management/introducing-the-aws-credits-detail-page/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "console, tool, or SDK feature; no API"
  work      = false
}

case "decision-post-no-work-introducing-the-landing-zone-accelerator" {
  post      = "https://aws.amazon.com/blogs/security/introducing-the-landing-zone-accelerator-on-aws-universal-configuration-and-lza-compliance-workbook/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-introducing-the-lbc-ingress-to-gateway-a" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/introducing-the-lbc-ingress-to-gateway-api-migration-toolkit/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-introducing-the-new-aws-cloud-quest-ai-p" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/introducing-the-new-aws-cloud-quest-ai-powered-practice-hands-on-building-and-a-path-to-official-aws-badges/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "training or certification program; no API"
  work      = false
}

case "decision-post-no-work-introducing-the-next-generation-aws-vpn" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/introducing-the-next-generation-aws-vpn-client-with-cli-support-and-admin-controls/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-introducing-the-snowflake-and-aws-custom" {
  post      = "https://aws.amazon.com/blogs/architecture/introducing-the-snowflake-and-aws-custom-lens-for-the-aws-well-architected-framework/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "partner, Marketplace, or customer offering; no provider resource"
  work      = false
}

case "decision-post-no-work-introducing-the-updated-aws-user-guide-t" {
  post      = "https://aws.amazon.com/blogs/security/introducing-the-updated-aws-user-guide-to-governance-risk-and-compliance-for-responsible-ai-adoption/"
  as_of     = "2026-11-24T19:58:41Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-introducing-tolap-object-level-access-co" {
  post      = "https://aws.amazon.com/blogs/opensource/introducing-tolap-object-level-access-control-for-ai-agent-tools/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "open source SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-introducing-web-search-on-amazon-bedrock" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-web-search-on-amazon-bedrock-agentcore/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-introducing-web-search-on-amazon-bedrock-2" {
  post      = "https://aws.amazon.com/blogs/machine-learning/introducing-web-search-on-amazon-bedrock-for-foundation-model-grounding/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-investigate-your-aws-account-activity-in" {
  post      = "https://aws.amazon.com/blogs/mt/investigate-your-aws-account-activity-in-plain-language-with-amazon-q/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "console feature; no API change"
  work      = false
}

case "decision-post-no-work-invoke-aws-services-directly-from-amazon" {
  post      = "https://aws.amazon.com/blogs/database/invoke-aws-services-directly-from-amazon-rds-for-sql-server-2025/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance type version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-ipv6-addressing-with-amazon-redshift" {
  post      = "https://aws.amazon.com/blogs/big-data/ipv6-addressing-with-amazon-redshift/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-karpenter-v1-15-gpu-aware-provisioning-s" {
  post      = "https://aws.amazon.com/blogs/containers/karpenter-v1-15-gpu-aware-provisioning-smarter-node-repair-and-more/"
  as_of     = "2026-11-20T16:06:49Z"
  kind      = "decision-post-no-work"
  note      = "open source SDK or developer tooling (Karpenter)"
  work      = false
}

case "decision-post-no-work-knowing-when-new-open-source-database-en" {
  post      = "https://aws.amazon.com/blogs/database/knowing-when-new-open-source-database-engine-versions-release-on-amazon-aurora-and-amazon-rds/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-kotak-bank-modernizes-microledgers-using" {
  post      = "https://aws.amazon.com/blogs/industries/kotak-bank-modernizes-microledgers-using-amazon-dynamodb-for-predictable-low-latency-at-scale/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-labmakeraipoweredinstantpersonalizedhand" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/labmakeraipoweredinstantpersonalizedhands-onlabs/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-landing-zone-accelerator-independent-ass" {
  post      = "https://aws.amazon.com/blogs/security/landing-zone-accelerator-independent-assessment-report-for-c52020-now-available-on-aws-artifact/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "compliance report or certification; no API"
  work      = false
}

case "decision-post-no-work-launching-ui-for-generative-ai-inference" {
  post      = "https://aws.amazon.com/blogs/machine-learning/launching-ui-for-generative-ai-inference-recommendations-in-amazon-sagemaker-ai/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "console, tool, or SDK feature; no API"
  work      = false
}

case "decision-post-no-work-llm-optimization-integration-for-amazon" {
  post      = "https://aws.amazon.com/blogs/machine-learning/llm-optimization-integration-for-amazon-sagemaker-python-sdk/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "console, tool, or SDK feature; no API"
  work      = false
}

case "decision-post-no-work-manage-amazon-sagemaker-hyperpod-spaces" {
  post      = "https://aws.amazon.com/blogs/machine-learning/manage-amazon-sagemaker-hyperpod-spaces-directly-from-sagemaker-studio/"
  as_of     = "2026-11-20T15:34:13Z"
  kind      = "decision-post-no-work"
  note      = "Studio console feature; spaces run on the HyperPod EKS cluster"
  work      = false
}

case "decision-post-no-work-manage-storage-consumption-at-scale-with" {
  post      = "https://aws.amazon.com/blogs/storage/manage-storage-consumption-at-scale-with-quotas-on-amazon-fsx-for-netapp-ontap/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-managing-identity-source-transition-for" {
  post      = "https://aws.amazon.com/blogs/security/managing-identity-source-transition-for-aws-iam-identity-center/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-materialize-once-query-anywhere-introduc" {
  post      = "https://aws.amazon.com/blogs/big-data/materialize-once-query-anywhere-introducing-iceberg-materialized-views-in-amazon-redshift/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "SQL feature (CREATE MATERIALIZED VIEW); no new resource or argument"
  work      = false
}

case "decision-post-no-work-mcp-went-stateless-is-your-aws-mcp-serve" {
  post      = "https://aws.amazon.com/blogs/architecture/mcp-went-stateless-is-your-aws-mcp-server-deployment-well-architected/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-measuring-and-improving-search-quality-w" {
  post      = "https://aws.amazon.com/blogs/big-data/measuring-and-improving-search-quality-with-amazon-opensearch-service/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-meet-amazon-redshift-rg-aws-graviton-bas" {
  post      = "https://aws.amazon.com/blogs/big-data/meet-amazon-redshift-rg-aws-graviton-based-instances-with-an-integrated-data-lake-query-engine-delivering-up-to-2-4x-better-performance-at-30-lower-price-than-ra3/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-meet-our-newest-aws-heroes-may-2026" {
  post      = "https://aws.amazon.com/blogs/aws/meet-our-newest-aws-heroes-may-2026/"
  as_of     = "2026-11-24T19:58:41Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-meta-ads-is-now-available-in-aws-quick" {
  post      = "https://aws.amazon.com/blogs/machine-learning/meta-ads-is-now-available-in-aws-quick/"
  as_of     = "2026-11-23T16:32:50Z"
  kind      = "decision-post-no-work"
  note      = "Meta Ads connector inside AWS Quick; no AWS API change"
  work      = false
}

case "decision-post-no-work-metas-muse-spark-open-now-available-in-a" {
  post      = "https://aws.amazon.com/blogs/machine-learning/metas-muse-spark-open-now-available-in-amazon-sagemaker-jumpstart/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-microcredentials-from-aws-are-now-free-h" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/microcredentials-from-aws-are-now-free-heres-why-that-matters/"
  as_of     = "2026-11-24T19:58:41Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-migrate-azure-sql-managed-instance-to-am" {
  post      = "https://aws.amazon.com/blogs/modernizing-with-aws/migrate-azure-sql-managed-instance-to-amazon-rds-for-sql-server-with-byom/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-migrate-cloud-sql-for-mysql-to-amazon-au" {
  post      = "https://aws.amazon.com/blogs/database/migrate-cloud-sql-for-mysql-to-amazon-aurora-and-amazon-rds-for-mysql-using-aws-dms/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-migrate-jms-applications-to-amazon-mq-fo" {
  post      = "https://aws.amazon.com/blogs/big-data/migrate-jms-applications-to-amazon-mq-for-rabbitmq-with-minimal-changes/"
  as_of     = "2026-11-24T18:38:06Z"
  kind      = "decision-post-no-work"
  note      = "how-to guide; no new API"
  work      = false
}

case "decision-post-no-work-migrate-vmware-storage-to-amazon-fsx-for" {
  post      = "https://aws.amazon.com/blogs/storage/migrate-vmware-storage-to-amazon-fsx-for-netapp-ontap-using-aws-transform/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "AWS Transform features; the provider has no Transform resources"
  work      = false
}

case "decision-post-no-work-migrating-data-from-an-amazon-aurora-sna" {
  post      = "https://aws.amazon.com/blogs/database/migrating-data-from-an-amazon-aurora-snapshot-into-amazon-aurora-dsql/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-mixture-of-experts-kernel-engineering-on" {
  post      = "https://aws.amazon.com/blogs/machine-learning/mixture-of-experts-kernel-engineering-on-amazon-sagemaker-ai/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-modernize-amazon-redshift-ra3-to-rg-migr" {
  post      = "https://aws.amazon.com/blogs/big-data/modernize-amazon-redshift-ra3-to-rg-migration-best-practices/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance type version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-modernize-apache-spark-workflows-using-s" {
  post      = "https://aws.amazon.com/blogs/big-data/modernize-apache-spark-workflows-using-spark-connect-on-amazon-emr-on-amazon-ec2/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-modernize-net-applications-from-the-comm" {
  post      = "https://aws.amazon.com/blogs/dotnet/modernize-net-applications-from-the-command-line-with-atx-cli/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "AWS Transform features; the provider has no Transform resources"
  work      = false
}

case "decision-post-no-work-monitor-self-managed-databases-with-amaz" {
  post      = "https://aws.amazon.com/blogs/database/monitor-self-managed-databases-with-amazon-cloudwatch-database-insights/"
  as_of     = "2026-11-20T16:20:53Z"
  kind      = "decision-post-no-work"
  note      = "no API change found; set up with the CloudWatch agent"
  work      = false
}

case "decision-post-no-work-monitor-valkey-clusters-with-opentelemet" {
  post      = "https://aws.amazon.com/blogs/database/monitor-valkey-clusters-with-opentelemetry-metrics-in-amazon-elasticache/"
  as_of     = "2026-11-20T16:08:15Z"
  kind      = "decision-post-no-work"
  note      = "OpenTelemetry metrics are set up in CloudWatch; no ElastiCache API change"
  work      = false
}

case "decision-post-no-work-monitoring-production-agent-lifecycle-wi" {
  post      = "https://aws.amazon.com/blogs/machine-learning/monitoring-production-agent-lifecycle-with-aws-devops-agent-and-agentcore-evaluations/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-multimodal-evaluators-mllm-as-a-judge-fo" {
  post      = "https://aws.amazon.com/blogs/machine-learning/multimodal-evaluators-mllm-as-a-judge-for-image-to-text-tasks-in-strands-evals/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-natural-language-queries-on-oracle-datab" {
  post      = "https://aws.amazon.com/blogs/database/natural-language-queries-on-oracle-database-26ai-getting-started-with-select-ai-on-amazon-rds-for-oracle-with-amazon-bedrock/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-new-agent-skill-amazon-sagemaker-optimiz" {
  post      = "https://aws.amazon.com/blogs/machine-learning/new-agent-skill-amazon-sagemaker-optimized-generative-ai-inference-for-your-coding-agent/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-new-compliance-guidance-available-hitrus" {
  post      = "https://aws.amazon.com/blogs/security/new-compliance-guidance-available-hitrust-i1-on-aws/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "compliance report or certification; no API"
  work      = false
}

case "decision-post-no-work-new-digital-courses-for-how-to-optimize" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/new-digital-courses-for-how-to-optimize-ai-compute-and-containers-on-aws/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-new-in-amazon-bedrock-agentcore-build-ag" {
  post      = "https://aws.amazon.com/blogs/machine-learning/new-in-amazon-bedrock-agentcore-build-agents-with-broader-knowledge-and-continuous-learning/"
  as_of     = "2026-11-24T18:38:06Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, or analysis feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-new-in-aws-quick-more-capable-flows-an-u" {
  post      = "https://aws.amazon.com/blogs/machine-learning/new-in-aws-quick-more-capable-flows-an-updated-web-experience-and-agents-that-work-together/"
  as_of     = "2026-11-21T01:22:47Z"
  kind      = "decision-post-no-work"
  note      = "Quick product roundup; no AWS API change"
  work      = false
}

case "decision-post-no-work-new-low-cost-burstable-amazon-ec2-t8i-in" {
  post      = "https://aws.amazon.com/blogs/aws/new-low-cost-burstable-amazon-ec2-t8i-instances-are-generally-available/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "engine or instance type version"
  work      = false
}

case "decision-post-no-work-now-available-amazon-ec2-m9g-and-m9gd-in" {
  post      = "https://aws.amazon.com/blogs/aws/now-available-amazon-ec2-m9g-and-m9gd-instances-powered-by-new-aws-graviton5-processors/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance type version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-now-open-aws-local-zones-in-bogota-colom" {
  post      = "https://aws.amazon.com/blogs/infrastructure-sustainability/now-open-aws-local-zones-in-bogota-colombia/"
  as_of     = "2026-11-20T14:54:04Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-observing-aws-lambda-durable-functions-w" {
  post      = "https://aws.amazon.com/blogs/compute/observing-aws-lambda-durable-functions-with-the-durable-execution-telemetry-exporter/"
  as_of     = "2026-11-20T15:32:46Z"
  kind      = "decision-post-no-work"
  note      = "SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-offline-assessment-and-conversion-with-a" {
  post      = "https://aws.amazon.com/blogs/database/offline-assessment-and-conversion-with-ai-agents-in-aws-dms/"
  as_of     = "2026-11-20T16:06:50Z"
  kind      = "decision-post-no-work"
  note      = "DMS Schema Conversion assistant feature; no new resource or argument"
  work      = false
}

case "decision-post-no-work-openai-models-and-codex-on-amazon-bedroc" {
  post      = "https://aws.amazon.com/blogs/machine-learning/openai-models-and-codex-on-amazon-bedrock-are-now-generally-available/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-opening-the-aws-european-sovereign-cloud" {
  post      = "https://aws.amazon.com/blogs/aws/opening-the-aws-european-sovereign-cloud/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-opensearch-agent-skills-bring-built-in-i" {
  post      = "https://aws.amazon.com/blogs/big-data/opensearch-agent-skills-bring-built-in-intelligence-to-your-agentic-ide/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-optimize-activity-placement-in-amazon-co" {
  post      = "https://aws.amazon.com/blogs/contact-center/optimize-activity-placement-in-amazon-connect-scheduling/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-optimize-blueprint-extraction-accuracy-i" {
  post      = "https://aws.amazon.com/blogs/machine-learning/optimize-blueprint-extraction-accuracy-in-amazon-bedrock-data-automation/"
  as_of     = "2026-11-24T18:38:06Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, or analysis feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-optimizing-correlated-subqueries-in-amaz" {
  post      = "https://aws.amazon.com/blogs/database/optimizing-correlated-subqueries-in-amazon-aurora-postgresql/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-orchestrate-automated-response-for-amazo" {
  post      = "https://aws.amazon.com/blogs/storage/orchestrate-automated-response-for-amazon-guardduty-malware-protection-for-aws-backup-at-scale/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-orchestrate-duckdb-analytics-pipelines-w" {
  post      = "https://aws.amazon.com/blogs/big-data/orchestrate-duckdb-analytics-pipelines-with-amazon-mwaa/"
  as_of     = "2026-11-20T16:06:50Z"
  kind      = "decision-post-no-work"
  note      = "operators in DAG code; no API change"
  work      = false
}

case "decision-post-no-work-ospar-2026-report-now-available-with-167" {
  post      = "https://aws.amazon.com/blogs/security/ospar-2026-report-now-available-with-167-services-in-scope/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-our-first-2026-heroes-cohort-is-here" {
  post      = "https://aws.amazon.com/blogs/aws/our-first-2026-heroes-cohort-is-here/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-part-2-amazon-bedrock-cost-attribution-w" {
  post      = "https://aws.amazon.com/blogs/machine-learning/part-2-amazon-bedrock-cost-attribution-with-amazon-athena-and-cudos/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-pathway-s-brain-inspired-architecture-de" {
  post      = "https://aws.amazon.com/blogs/machine-learning/pathway-s-brain-inspired-architecture-development-on-amazon-sagemaker-hyperpod/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-pegasus-1-5-from-twelvelabs-is-now-avail" {
  post      = "https://aws.amazon.com/blogs/machine-learning/pegasus-1-5-from-twelvelabs-is-now-available-in-amazon-bedrock/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-planning-a-migration-from-aws-outposts-f" {
  post      = "https://aws.amazon.com/blogs/infrastructure-sustainability/planning-a-migration-from-aws-outposts-first-generation-to-second-generation/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-private-offer-auto-renewals-scale-predic" {
  post      = "https://aws.amazon.com/blogs/awsmarketplace/private-offer-auto-renewals-scale-predictable-revenue-with-aws-marketplace/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "AWS Marketplace private offers; no provider resources"
  work      = false
}

case "decision-post-no-work-programmatically-understand-your-aws-ent" {
  post      = "https://aws.amazon.com/blogs/aws-cloud-financial-management/programmatically-understand-your-aws-enterprise-support-charges-with-the-aws-billing-api/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "Billing API read operations; no resource"
  work      = false
}

case "decision-post-no-work-protect-identity-data-with-point-in-time" {
  post      = "https://aws.amazon.com/blogs/security/protect-identity-data-with-point-in-time-recovery-in-amazon-cognito/"
  as_of     = "2026-11-23T23:28:53Z"
  kind      = "decision-post-no-work"
  note      = "restore operations only (initiate, start, cancel); no user pool setting"
  work      = false
}

case "decision-post-no-work-protecting-your-secrets-from-tomorrows-q" {
  post      = "https://aws.amazon.com/blogs/security/protecting-your-secrets-from-tomorrows-quantum-risks/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-prove-your-agentic-ai-skills-two-new-mic" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/prove-your-agentic-ai-skills-two-new-microcredentials-now-available/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-provisioning-dms-schema-conversion-via-a" {
  post      = "https://aws.amazon.com/blogs/database/provisioning-dms-schema-conversion-via-aws-cloudformation/"
  as_of     = "2026-11-24T18:38:06Z"
  kind      = "decision-post-no-work"
  note      = "how-to guide; no new API"
  work      = false
}

case "decision-post-no-work-pythonoperator-and-bashoperator-now-avai" {
  post      = "https://aws.amazon.com/blogs/big-data/pythonoperator-and-bashoperator-now-available-on-amazon-managed-workflows-for-apache-airflow-amazon-mwaa-serverless/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "operators in DAG code; no API change"
  work      = false
}

case "decision-post-no-work-query-across-accounts-and-table-formats" {
  post      = "https://aws.amazon.com/blogs/big-data/query-across-accounts-and-table-formats-with-multi-catalog-in-amazon-emr/"
  as_of     = "2026-11-20T15:34:13Z"
  kind      = "decision-post-no-work"
  note      = "Spark catalog configuration in EMR 8.1.0; no API change"
  work      = false
}

case "decision-post-no-work-real-world-reasoning-how-amazon-nova-lit" {
  post      = "https://aws.amazon.com/blogs/machine-learning/real-world-reasoning-how-amazon-nova-lite-2-0-handles-complex-customer-support-scenarios/"
  as_of     = "2026-11-24T20:31:02Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-recommended-resilience-testing-in-the-ne" {
  post      = "https://aws.amazon.com/blogs/architecture/recommended-resilience-testing-in-the-next-generation-of-aws-resilience-hub/"
  as_of     = "2026-11-20T15:35:03Z"
  kind      = "decision-post-no-work"
  note      = "testing recommendations are read-only; tests run from Resilience Hub"
  work      = false
}

case "decision-post-no-work-reduce-inference-cold-starts-on-amazon-s" {
  post      = "https://aws.amazon.com/blogs/machine-learning/reduce-inference-cold-starts-on-amazon-sagemaker-hyperpod-with-model-caching/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "HyperPod Inference operator configuration on the cluster; no resource"
  work      = false
}

case "decision-post-no-work-reduce-testing-time-by-up-to-90-introduc" {
  post      = "https://aws.amazon.com/blogs/contact-center/reduce-testing-time-by-up-to-90-introducing-native-testing-and-simulation-for-amazon-connect/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-reducing-cross-az-latency-with-the-aws-l" {
  post      = "https://aws.amazon.com/blogs/compute/reducing-cross-az-latency-with-the-aws-lambda-metadata-endpoint/"
  as_of     = "2026-11-20T15:34:13Z"
  kind      = "decision-post-no-work"
  note      = "execution environment endpoint; no API change"
  work      = false
}

case "decision-post-no-work-remap-amazon-eks-namespaces-on-restore-w" {
  post      = "https://aws.amazon.com/blogs/storage/remap-amazon-eks-namespaces-on-restore-with-aws-backup-resource-modifiers/"
  as_of     = "2026-11-20T16:06:50Z"
  kind      = "decision-post-no-work"
  note      = "restore job option; no new resource or argument"
  work      = false
}

case "decision-post-no-work-resolve-and-prevent-operational-incident" {
  post      = "https://aws.amazon.com/blogs/devops/resolve-and-prevent-operational-incidents-with-aws-devops-agent-and-new-relic/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-resolve-duplicate-health-records-with-aw" {
  post      = "https://aws.amazon.com/blogs/industries/resolve-duplicate-health-records-with-aws-healthlake/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-resolving-concurrent-write-conflicts-for" {
  post      = "https://aws.amazon.com/blogs/big-data/resolving-concurrent-write-conflicts-for-apache-iceberg-tables-in-amazon-redshift/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "SQL engine feature (Iceberg write conflicts); no new resource or argument"
  work      = false
}

case "decision-post-no-work-restrict-access-to-sensitive-documents-i" {
  post      = "https://aws.amazon.com/blogs/machine-learning/restrict-access-to-sensitive-documents-in-your-amazon-quick-knowledge-bases-for-amazon-s3/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-rethinking-access-control-for-rag-with-a" {
  post      = "https://aws.amazon.com/blogs/machine-learning/rethinking-access-control-for-rag-with-amazon-quick-and-amazon-bedrock/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-run-apache-spark-and-iceberg-4-5x-faster" {
  post      = "https://aws.amazon.com/blogs/big-data/run-apache-spark-and-iceberg-4-5x-faster-than-open-source-spark-with-amazon-emr/"
  as_of     = "2026-11-24T20:47:36Z"
  kind      = "decision-post-no-work"
  note      = "engine or runtime performance; no API"
  work      = false
}

case "decision-post-no-work-run-generative-ai-inference-with-amazon" {
  post      = "https://aws.amazon.com/blogs/machine-learning/run-generative-ai-inference-with-amazon-bedrock-in-asia-pacific-new-zealand/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-run-nvidia-nemotron-and-openai-gpt-oss-m" {
  post      = "https://aws.amazon.com/blogs/machine-learning/run-nvidia-nemotron-and-openai-gpt-oss-models-on-amazon-bedrock-in-aws-govcloud-us/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-run-your-whole-selling-business-in-aws-q" {
  post      = "https://aws.amazon.com/blogs/machine-learning/run-your-whole-selling-business-in-aws-quick/"
  as_of     = "2026-11-20T16:06:49Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick app feature; no API change"
  work      = false
}

case "decision-post-no-work-running-apache-kafka-with-amazon-s3-file" {
  post      = "https://aws.amazon.com/blogs/storage/running-apache-kafka-with-amazon-s3-files/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-running-containerized-hybrid-nodes-with" {
  post      = "https://aws.amazon.com/blogs/containers/running-containerized-hybrid-nodes-with-amazon-elastic-kubernetes-service/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-running-self-hosted-ai-agent-sandboxes-w" {
  post      = "https://aws.amazon.com/blogs/compute/running-self-hosted-ai-agent-sandboxes-with-aws-lambda-microvms/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-safely-releasing-frontier-models-to-cust" {
  post      = "https://aws.amazon.com/blogs/machine-learning/safely-releasing-frontier-models-to-customers/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "analyst recognition or company news; no API"
  work      = false
}

case "decision-post-no-work-sap-data-ingestion-and-replication-with" {
  post      = "https://aws.amazon.com/blogs/big-data/sap-data-ingestion-and-replication-with-aws-glue-zero-etl/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-sapphire-2026-how-aws-is-helping-sap-cus" {
  post      = "https://aws.amazon.com/blogs/awsforsap/sapphire-2026-how-aws-is-helping-sap-customers-move-faster-and-build-more/"
  as_of     = "2026-11-24T19:58:41Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-scale-analytics-with-amazon-redshift-mul" {
  post      = "https://aws.amazon.com/blogs/big-data/scale-analytics-with-amazon-redshift-multi-warehouse-enhancements/"
  as_of     = "2026-11-24T18:38:05Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-scale-down-kinesis-data-streams-on-deman" {
  post      = "https://aws.amazon.com/blogs/big-data/scale-down-kinesis-data-streams-on-demand-capacity-with-oda-warm-throughput/"
  as_of     = "2026-11-20T16:20:53Z"
  kind      = "decision-post-no-work"
  note      = "existing warm_throughput_mib_ps; scaling down needs no API change"
  work      = false
}

case "decision-post-no-work-scaling-amazon-timestream-for-influxdb-3" {
  post      = "https://aws.amazon.com/blogs/database/scaling-amazon-timestream-for-influxdb-3-enterprise-right-sizing-for-stability-and-cost/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-schedule-notebook-runs-in-amazon-sagemak" {
  post      = "https://aws.amazon.com/blogs/big-data/schedule-notebook-runs-in-amazon-sagemaker-unified-studio/"
  as_of     = "2026-11-24T18:46:08Z"
  kind      = "decision-post-no-work"
  note      = "scheduling is in the Unified Studio UI with no API; notebooks are content"
  work      = false
}

case "decision-post-no-work-secure-mcp-integrations-for-aws-devops-a" {
  post      = "https://aws.amazon.com/blogs/devops/secure-mcp-integrations-for-aws-devops-agent-with-amazon-bedrock-agentcore/"
  as_of     = "2026-11-20T22:19:35Z"
  kind      = "decision-post-no-work"
  note      = "best practices for MCP tools through AgentCore Gateway; no new API"
  work      = false
}

case "decision-post-no-work-secure-token-generation-for-amazon-ivs-r" {
  post      = "https://aws.amazon.com/blogs/media/secure-token-generation-for-amazon-ivs-real-time-streaming-with-aws-waf/"
  as_of     = "2026-11-20T16:06:49Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-securing-multi-team-amazon-neptune-with" {
  post      = "https://aws.amazon.com/blogs/database/securing-multi-team-amazon-neptune-with-tag-based-access-control/"
  as_of     = "2026-11-21T01:22:47Z"
  kind      = "decision-post-no-work"
  note      = "uses existing IAM tag-based access control"
  work      = false
}

case "decision-post-no-work-security-hub-extended-adds-supply-chain" {
  post      = "https://aws.amazon.com/blogs/security/security-hub-extended-adds-supply-chain-security-as-its-tenth-category/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "partner, Marketplace, or customer offering; no provider resource"
  work      = false
}

case "decision-post-no-work-security-is-a-team-sport-aws-at-rsac-202" {
  post      = "https://aws.amazon.com/blogs/security/security-is-a-team-sport-aws-at-rsac-2026-conference/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-september-2026-new-offerings" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/september-2026-new-offerings/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-serve-live-governed-data-in-ai-built-app" {
  post      = "https://aws.amazon.com/blogs/machine-learning/serve-live-governed-data-in-ai-built-apps-with-amazon-quick/"
  as_of     = "2026-11-20T16:20:53Z"
  kind      = "decision-post-no-work"
  note      = "apps are built in Quick; the apps API has no create operation"
  work      = false
}

case "decision-post-no-work-set-up-your-ai-coding-agent-to-build-wit" {
  post      = "https://aws.amazon.com/blogs/compute/set-up-your-ai-coding-agent-to-build-with-aws-step-functions/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-simplify-ai-infrastructure-for-aws-train" {
  post      = "https://aws.amazon.com/blogs/containers/simplify-ai-infrastructure-for-aws-trainium-and-elastic-fabric-adapter-with-kubernetes-dynamic-resource-allocation/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-simplify-aws-control-tower-governance-wi" {
  post      = "https://aws.amazon.com/blogs/mt/simplify-aws-control-tower-governance-with-enhanced-aws-cloudformation-hooks/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-simplify-aws-outposts-lifecycle-manageme" {
  post      = "https://aws.amazon.com/blogs/compute/simplify-aws-outposts-lifecycle-management/"
  as_of     = "2026-11-24T18:38:06Z"
  kind      = "decision-post-no-work"
  note      = "how-to guide; no new API"
  work      = false
}

case "decision-post-no-work-simplify-cross-account-stream-processing" {
  post      = "https://aws.amazon.com/blogs/database/simplify-cross-account-stream-processing-with-aws-lambda-and-amazon-dynamodb/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-simplify-hybrid-kubernetes-networking-wi" {
  post      = "https://aws.amazon.com/blogs/containers/simplify-hybrid-kubernetes-networking-with-amazon-eks-hybrid-nodes-gateway/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-simplify-network-segmentation-for-aws-ou" {
  post      = "https://aws.amazon.com/blogs/compute/simplify-network-segmentation-for-aws-outposts-racks-with-multiple-local-gateway-routing-domains/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-smart-approvals-in-amazon-quick-human-ov" {
  post      = "https://aws.amazon.com/blogs/machine-learning/smart-approvals-in-amazon-quick-human-oversight-where-it-matters/"
  as_of     = "2026-11-20T16:06:50Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API change"
  work      = false
}

case "decision-post-no-work-sp-global-data-integration-expands-amazo" {
  post      = "https://aws.amazon.com/blogs/machine-learning/sp-global-data-integration-expands-amazon-quick-research-capabilities/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-spring-2026-pci-dss-and-pci-3ds-complian" {
  post      = "https://aws.amazon.com/blogs/security/spring-2026-pci-dss-and-pci-3ds-compliance-packages-for-aws-now-available/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "compliance report or certification; no API"
  work      = false
}

case "decision-post-no-work-spring-2026-soc-1-2-and-3-reports-are-no" {
  post      = "https://aws.amazon.com/blogs/security/spring-2026-soc-1-2-and-3-reports-are-now-available-with-188-services-in-scope/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "compliance report or certification; no API"
  work      = false
}

case "decision-post-no-work-spring-2026-soc-1-and-2-reports-are-now" {
  post      = "https://aws.amazon.com/blogs/security/spring-2026-soc-1-and-2-reports-are-now-available-in-oscal-format/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "compliance report or certification; no API"
  work      = false
}

case "decision-post-no-work-spring-ai-sdk-for-amazon-bedrock-agentco" {
  post      = "https://aws.amazon.com/blogs/machine-learning/spring-ai-sdk-for-amazon-bedrock-agentcore-is-now-generally-available/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-staonuk-how-a-new-transpacific-subsea-ca" {
  post      = "https://aws.amazon.com/blogs/infrastructure-sustainability/staonuk-how-a-new-transpacific-subsea-cable-will-reshape-cloud-connectivity-between-north-america-and-japan/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-stop-hand-tuning-kernels-how-neuron-agen" {
  post      = "https://aws.amazon.com/blogs/machine-learning/stop-hand-tuning-kernels-how-neuron-agentic-development-accelerates-aws-trainium-optimizations/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "console, tool, or SDK feature; no API"
  work      = false
}

case "decision-post-no-work-store-and-process-large-strings-in-amazo" {
  post      = "https://aws.amazon.com/blogs/big-data/store-and-process-large-strings-in-amazon-redshift-super-columns/"
  as_of     = "2026-11-20T16:06:50Z"
  kind      = "decision-post-no-work"
  note      = "engine or instance type version"
  work      = false
}

case "decision-post-no-work-streaming-benchmark-and-recommendation-r" {
  post      = "https://aws.amazon.com/blogs/machine-learning/streaming-benchmark-and-recommendation-results-to-mlflow-with-amazon-sagemaker-ai/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "console, tool, or SDK feature; no API"
  work      = false
}

case "decision-post-no-work-streamline-apache-kafka-cluster-operatio" {
  post      = "https://aws.amazon.com/blogs/big-data/streamline-apache-kafka-cluster-operations-and-migrations-with-agent-skills-for-amazon-msk/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-streamline-aws-client-vpn-usage-reportin" {
  post      = "https://aws.amazon.com/blogs/networking-and-content-delivery/streamline-aws-client-vpn-usage-reporting-with-amazon-cloudwatch-logs-insights-queries/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-streamline-ransomware-protection-while-r" {
  post      = "https://aws.amazon.com/blogs/storage/streamline-ransomware-protection-while-reducing-cost-with-logically-air-gapped-vault-primary-backup/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-streamlining-amazon-sidewalk-device-flee" {
  post      = "https://aws.amazon.com/blogs/iot/streamlining-amazon-sidewalk-device-fleet-management-with-aws-iot-cores-new-bulk-operations/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-streamlining-generative-ai-development-w" {
  post      = "https://aws.amazon.com/blogs/machine-learning/streamlining-generative-ai-development-with-mlflow-v3-10-on-amazon-sagemaker-ai/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-structured-outputs-for-anthropic-claude" {
  post      = "https://aws.amazon.com/blogs/machine-learning/structured-outputs-for-anthropic-claude-models-on-amazon-bedrock/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "InvokeModel request option; no resources to create"
  work      = false
}

case "decision-post-no-work-structured-outputs-on-amazon-bedrock-sch" {
  post      = "https://aws.amazon.com/blogs/machine-learning/structured-outputs-on-amazon-bedrock-schema-compliant-ai-responses/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-submit-up-to-100000-bioinformatics-workf" {
  post      = "https://aws.amazon.com/blogs/industries/submit-up-to-100000-bioinformatics-workflow-runs-with-a-single-api-call-in-aws-healthomics/"
  as_of     = "2026-11-24T19:58:41Z"
  kind      = "decision-post-no-work"
  note      = "one-shot job or run operations; no lasting resource"
  work      = false
}

case "decision-post-no-work-summer-2026-soc-1-report-is-now-availabl" {
  post      = "https://aws.amazon.com/blogs/security/summer-2026-soc-1-report-is-now-available-with-185-services-in-scope/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "compliance report or certification; no API"
  work      = false
}

case "decision-post-no-work-supercharge-regulated-workloads-with-cla" {
  post      = "https://aws.amazon.com/blogs/machine-learning/supercharge-regulated-workloads-with-claude-code-and-amazon-bedrock/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-supporting-asds-multi-factor-authenticat" {
  post      = "https://aws.amazon.com/blogs/security/supporting-asds-multi-factor-authentication-campaign-why-mfa-matters-more-than-ever/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-take-on-your-most-ambitious-work-with-gp" {
  post      = "https://aws.amazon.com/blogs/machine-learning/take-on-your-most-ambitious-work-with-gpt-6-astra-on-amazon-bedrock/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-teaching-models-to-forget-selective-unle" {
  post      = "https://aws.amazon.com/blogs/machine-learning/teaching-models-to-forget-selective-unlearning-with-amazon-nova/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-the-aws-mcp-server-is-now-generally-avai" {
  post      = "https://aws.amazon.com/blogs/aws/the-aws-mcp-server-is-now-generally-available/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-the-aws-state-of-cost-efficiency-report" {
  post      = "https://aws.amazon.com/blogs/aws-cloud-financial-management/the-aws-state-of-cost-efficiency-report/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "analyst recognition or company news; no API"
  work      = false
}

case "decision-post-no-work-the-operations-gap-between-deploying-an" {
  post      = "https://aws.amazon.com/blogs/containers/the-operations-gap-between-deploying-an-application-and-running-it-forever/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "customer story or how-to guide"
  work      = false
}

case "decision-post-no-work-this-month-in-aws-devops-agent-november" {
  post      = "https://aws.amazon.com/blogs/mt/this-month-in-aws-devops-agent-november-2026/"
  as_of     = "2026-11-21T19:03:45Z"
  kind      = "decision-post-no-work"
  note      = "monthly roundup"
  work      = false
}

case "decision-post-no-work-this-month-in-aws-observability-august-s" {
  post      = "https://aws.amazon.com/blogs/mt/this-month-in-aws-observability-august-september-2026/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "roundup of earlier launches"
  work      = false
}

case "decision-post-no-work-track-aws-cloudformation-stacksets-deplo" {
  post      = "https://aws.amazon.com/blogs/devops/track-aws-cloudformation-stacksets-deployments-with-progress-visibility/"
  as_of     = "2026-11-20T14:54:04Z"
  kind      = "decision-post-no-work"
  note      = "progress details are read-only attributes; no new resource or argument"
  work      = false
}

case "decision-post-no-work-transfer-aws-accounts-between-aws-organi" {
  post      = "https://aws.amazon.com/blogs/mt/transfer-aws-accounts-between-aws-organizations-while-preserving-aws-lake-formation-permissions/"
  as_of     = "2026-11-24T18:38:06Z"
  kind      = "decision-post-no-work"
  note      = "how-to guide; no new API"
  work      = false
}

case "decision-post-no-work-transform-your-sales-organization-with-a" {
  post      = "https://aws.amazon.com/blogs/machine-learning/transform-your-sales-organization-with-amazon-quick-your-new-agentic-ai-teammate/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-transforming-professional-work-how-amazo" {
  post      = "https://aws.amazon.com/blogs/machine-learning/transforming-professional-work-how-amazon-quick-turns-document-creation-from-hours-into-minutes/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "AWS Quick feature; no API"
  work      = false
}

case "decision-post-no-work-troubleshoot-amazon-rds-for-oracle-to-am" {
  post      = "https://aws.amazon.com/blogs/database/troubleshoot-amazon-rds-for-oracle-to-amazon-redshift-dms-migrations-with-aws-devops-agent/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-troubleshoot-aws-tagging-compliance-with" {
  post      = "https://aws.amazon.com/blogs/mt/troubleshoot-aws-tagging-compliance-with-aws-resource-explorer/"
  as_of     = "2026-11-24T20:30:53Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-troubleshooting-environment-with-ai-anal" {
  post      = "https://aws.amazon.com/blogs/devops/troubleshooting-environment-with-ai-analysis-in-aws-elastic-beanstalk/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-try-the-new-console-experience-in-amazon" {
  post      = "https://aws.amazon.com/blogs/aws/try-the-new-console-experience-in-amazon-bedrock-optimized-for-anthropic-and-openai-compatible-apis/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "model availability; no provider change"
  work      = false
}

case "decision-post-no-work-turbocharge-your-applications-with-amazo" {
  post      = "https://aws.amazon.com/blogs/database/turbocharge-your-applications-with-amazon-documentdb-8-0/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "engine, runtime, or instance version; free-form or validated with SDK enum"
  work      = false
}

case "decision-post-no-work-twenty-years-of-amazon-s3-and-building-w" {
  post      = "https://aws.amazon.com/blogs/aws/twenty-years-of-amazon-s3-and-building-whats-next/"
  as_of     = "2026-11-24T20:13:45Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-understanding-how-backups-work-in-amazon" {
  post      = "https://aws.amazon.com/blogs/database/understanding-how-backups-work-in-amazon-aurora/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-unified-observability-in-amazon-opensear" {
  post      = "https://aws.amazon.com/blogs/big-data/unified-observability-in-amazon-opensearch-service-metrics-traces-and-ai-agent-debugging-in-a-single-interface/"
  as_of     = "2026-11-24T19:58:40Z"
  kind      = "decision-post-no-work"
  note      = "agent, console, SDK, or tool feature; no Terraform resource"
  work      = false
}

case "decision-post-no-work-unlock-cost-savings-with-incremental-sna" {
  post      = "https://aws.amazon.com/blogs/big-data/unlock-cost-savings-with-incremental-snapshot-billing-for-amazon-redshift-serverless-and-amazon-redshift-rg/"
  as_of     = "2026-11-24T18:29:13Z"
  kind      = "decision-post-no-work"
  note      = "pricing or billing change; no API"
  work      = false
}

case "decision-post-no-work-unlock-granular-resource-control-with-qu" {
  post      = "https://aws.amazon.com/blogs/big-data/unlock-granular-resource-control-with-queue-based-qmr-in-amazon-redshift-serverless/"
  as_of     = "2026-11-24T20:30:52Z"
  kind      = "decision-post-no-work"
  note      = "no SDK API change near the post"
  work      = false
}

case "decision-post-no-work-updates-to-aws-certified-machine-learnin" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/updates-to-aws-certified-machine-learning-engineer-associate-mla-c02/"
  as_of     = "2026-11-24T18:29:10Z"
  kind      = "decision-post-no-work"
  note      = "training or certification program; no API"
  work      = false
}

case "decision-post-no-work-upgrade-aws-glue-jobs-to-glue-6-0-with-a" {
  post      = "https://aws.amazon.com/blogs/big-data/upgrade-aws-glue-jobs-to-glue-6-0-with-ai-powered-spark-upgrades/"
  as_of     = "2026-11-20T15:54:19Z"
  kind      = "decision-post-no-work"
  note      = "engine or instance type version"
  work      = false
}

case "decision-post-no-work-upgrade-pyspark-from-spark-3-5-to-spark" {
  post      = "https://aws.amazon.com/blogs/big-data/upgrade-pyspark-from-spark-3-5-to-spark-4-0-with-aws-spark-upgrade-agent/"
  as_of     = "2026-11-24T18:29:11Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-upgrade-strategies-for-amazon-rds-for-my" {
  post      = "https://aws.amazon.com/blogs/database/upgrade-strategies-for-amazon-rds-for-mysql-8-0-to-8-4/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-upgrading-and-troubleshooting-amazon-mwa" {
  post      = "https://aws.amazon.com/blogs/big-data/upgrading-and-troubleshooting-amazon-mwaa-with-aws-agent-skills/"
  as_of     = "2026-11-20T16:06:50Z"
  kind      = "decision-post-no-work"
  note      = "SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-use-kimi-code-cli-with-models-on-amazon" {
  post      = "https://aws.amazon.com/blogs/machine-learning/use-kimi-code-cli-with-models-on-amazon-bedrock/"
  as_of     = "2026-11-20T16:06:49Z"
  kind      = "decision-post-no-work"
  note      = "SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-valkey-turns-two" {
  post      = "https://aws.amazon.com/blogs/database/valkey-turns-two/"
  as_of     = "2026-11-24T19:58:41Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-video-and-image-search-in-amazon-bedrock" {
  post      = "https://aws.amazon.com/blogs/machine-learning/video-and-image-search-in-amazon-bedrock-knowledge-base-using-marengo-3-0/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "embedding model choice uses the existing embedding_model_arn"
  work      = false
}

case "decision-post-no-work-visual-asset-management-system-2-6-relea" {
  post      = "https://aws.amazon.com/blogs/physical-ai/visual-asset-management-system-2-6-release/"
  as_of     = "2026-11-20T15:32:46Z"
  kind      = "decision-post-no-work"
  note      = "SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-want-more-deals-from-aws-sellers-enable" {
  post      = "https://aws.amazon.com/blogs/awsmarketplace/want-more-deals-from-aws-sellers-enable-express-private-offers/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "partner, Marketplace, or customer offering; no provider resource"
  work      = false
}

case "decision-post-no-work-we-invited-a-direct-competitor-into-secu" {
  post      = "https://aws.amazon.com/blogs/security/we-invited-a-direct-competitor-into-security-hub-extended-heres-why/"
  as_of     = "2026-11-20T15:54:18Z"
  kind      = "decision-post-no-work"
  note      = "company, Region, or program news"
  work      = false
}

case "decision-post-no-work-welcoming-the-aws-customer-incident-resp" {
  post      = "https://aws.amazon.com/blogs/security/welcoming-the-aws-customer-incident-response-team/"
  as_of     = "2026-11-24T19:58:41Z"
  kind      = "decision-post-no-work"
  note      = "company, partner, or program news; no API"
  work      = false
}

case "decision-post-no-work-well-architected-foundations-accelerator" {
  post      = "https://aws.amazon.com/blogs/mt/well-architected-foundations-accelerator-and-ongoing-assessment/"
  as_of     = "2026-11-20T16:06:50Z"
  kind      = "decision-post-no-work"
  note      = "AWS Transform features; the provider has no Transform resources"
  work      = false
}

case "decision-post-no-work-whats-new-for-aws-partners-at-reinvent-2" {
  post      = "https://aws.amazon.com/blogs/apn/whats-new-for-aws-partners-at-reinvent-2026/"
  as_of     = "2026-12-03T15:41:03Z"
  kind      = "decision-post-no-work"
  note      = "partner program roundup"
  work      = false
}

case "decision-post-no-work-whats-new-in-cohorts-studio-edit-collabo" {
  post      = "https://aws.amazon.com/blogs/training-and-certification/whats-new-in-cohorts-studio-edit-collaborate-and-scale/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "console, tool, or SDK feature; no API"
  work      = false
}

case "decision-post-no-work-working-with-foreign-key-constraints-in" {
  post      = "https://aws.amazon.com/blogs/database/working-with-foreign-key-constraints-in-aurora-dsql/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "SQL feature (foreign key constraints); no new resource or argument"
  work      = false
}

case "decision-post-no-work-working-with-identity-columns-and-sequen" {
  post      = "https://aws.amazon.com/blogs/database/working-with-identity-columns-and-sequences-in-aurora-dsql/"
  as_of     = "2026-11-24T19:58:39Z"
  kind      = "decision-post-no-work"
  note      = "how-to or architecture guide; no new API"
  work      = false
}

case "decision-post-no-work-write-your-own-training-loop-without-man" {
  post      = "https://aws.amazon.com/blogs/machine-learning/write-your-own-training-loop-without-managing-gpus-with-amazon-sagemaker-training-sessions/"
  as_of     = "2026-11-20T15:34:13Z"
  kind      = "decision-post-no-work"
  note      = "training sessions are runs started from the SDK, like training jobs; no resource"
  work      = false
}

case "decision-post-no-work-xais-grok-4-6-is-now-available-in-amazon" {
  post      = "https://aws.amazon.com/blogs/machine-learning/xais-grok-4-6-is-now-available-in-amazon-bedrock/"
  as_of     = "2026-11-20T15:54:17Z"
  kind      = "decision-post-no-work"
  note      = "model availability"
  work      = false
}

case "decision-post-no-work-your-last-hardware-decision-shouldnt-dec" {
  post      = "https://aws.amazon.com/blogs/aws-insights/your-last-hardware-decision-shouldnt-decide-what-you-build-next/"
  as_of     = "2026-11-20T15:32:47Z"
  kind      = "decision-post-no-work"
  note      = "SDK or developer tooling"
  work      = false
}

case "decision-post-no-work-zero-copy-access-to-apache-iceberg-table" {
  post      = "https://aws.amazon.com/blogs/big-data/zero-copy-access-to-apache-iceberg-tables-in-amazon-s3-from-salesforce-data-360-using-the-iceberg-rest-endpoint-from-aws-glue-data-catalog/"
  as_of     = "2026-11-24T18:29:12Z"
  kind      = "decision-post-no-work"
  note      = "partner, Marketplace, or customer offering; no provider resource"
  work      = false
}

# --- item-announcement: the What's New posts that issues filed or found for an item link (#27). Items decided created
# or duplicate from 2026-11-13 to 2026-12-04, whose issues link a post that was pulled and posted within the match
# window (3 days before the release to 7 days after). 14 are left out: 10 link a post outside the window, usually an
# earlier launch for context, 1 links a post that wasn't pulled, and 3 items aren't pulled. Any linked post is right.
# Three matches the issues don't link, but that announce another feature of the notes, were added after reading them.

case "item-ann-acm-2026-08-13" {
  item          = "aws-sdk-go-v2/acm/release-2026-08-13"
  kind          = "item-announcement"
  note          = "linked from #51316, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/08/AWS-Certificate-Manager-Email-DNS-Switch",
  ]
}

case "item-ann-acm-2026-11-29" {
  item          = "aws-sdk-go-v2/acm/release-2026-11-29"
  kind          = "item-announcement"
  note          = "linked from #51415, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-certificate-manager-essentials-pro-plans",
  ]
}

case "item-ann-acmpca-2026-12-01-2" {
  item          = "aws-sdk-go-v2/acmpca/release-2026-12-01.2"
  kind          = "item-announcement"
  note          = "linked from #51524, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/12/private-ca-service-affiliated-mode",
  ]
}

case "item-ann-agentregistry-2026-11-20" {
  item          = "aws-sdk-go-v2/agentregistry/release-2026-11-20"
  kind          = "item-announcement"
  note          = "linked from #51205, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/agent-registry-webbotauth-support",
  ]
}

case "item-ann-agentregistrycontrol-2026-11-20" {
  item          = "aws-sdk-go-v2/agentregistrycontrol/release-2026-11-20"
  kind          = "item-announcement"
  note          = "linked from #51193, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/agent-registry-webbotauth-support",
  ]
}

case "item-ann-agentregistrycontrol-2026-12-01-2" {
  item          = "aws-sdk-go-v2/agentregistrycontrol/release-2026-12-01.2"
  kind          = "item-announcement"
  note          = "linked from #51523, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/12/aws-agent-registry-fleet-view-governance",
  ]
}

case "item-ann-amplifygen3-2026-12-01" {
  item          = "aws-sdk-go-v2/amplifygen3/release-2026-12-01"
  kind          = "item-announcement"
  note          = "linked from #51484, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/reintroducing-aws-amplify-for-web-apps",
  ]
}

case "item-ann-appstream-2026-11-13" {
  item          = "aws-sdk-go-v2/appstream/release-2026-11-13"
  kind          = "item-announcement"
  note          = "linked from #51132, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/06/amazon-workspaces-ai",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-workspaces-AI-agents-connect-govern",
  ]
}

case "item-ann-appstream-2026-11-17" {
  item          = "aws-sdk-go-v2/appstream/release-2026-11-17"
  kind          = "item-announcement"
  note          = "linked from #51179, decided duplicate"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-workspaces-applications-smart-card-redirection",
  ]
}

case "item-ann-appstream-2026-11-19" {
  item          = "aws-sdk-go-v2/appstream/release-2026-11-19"
  kind          = "item-announcement"
  note          = "linked from #51169, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-workspaces-applications-webauthn-redirection",
  ]
}

case "item-ann-assurance-2026-12-01-2" {
  item          = "aws-sdk-go-v2/assurance/release-2026-12-01.2"
  kind          = "item-announcement"
  note          = "linked from #51534, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/12/aws-assurance-ga",
  ]
}

case "item-ann-athena-2026-11-06" {
  item          = "aws-sdk-go-v2/athena/release-2026-11-06"
  kind          = "item-announcement"
  note          = "linked from #50887, decided duplicate"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/athena-system-tables",
  ]
}

case "item-ann-autoscaling-2026-10-21" {
  item          = "aws-sdk-go-v2/autoscaling/release-2026-10-21"
  kind          = "item-announcement"
  note          = "linked from #50996, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/10/ec2-auto-scaling-launch-before-terminate",
  ]
}

case "item-ann-backup-2026-11-20" {
  item          = "aws-sdk-go-v2/backup/release-2026-11-20"
  kind          = "item-announcement"
  note          = "linked from #51204, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-backup-incremental-backups-dynamodb",
  ]
}

case "item-ann-backup-2026-11-29" {
  item          = "aws-sdk-go-v2/backup/release-2026-11-29"
  kind          = "item-announcement"
  note          = "linked from #51417, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-backup-on-premises-self-managed-workloads",
  ]
}

case "item-ann-backupexternal-2026-11-29" {
  item          = "aws-sdk-go-v2/backupexternal/release-2026-11-29"
  kind          = "item-announcement"
  note          = "linked from #51416, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-backup-on-premises-self-managed-workloads",
  ]
}

case "item-ann-bedrock-2025-12-03" {
  item          = "aws-sdk-go-v2/bedrock/release-2025-12-03"
  kind          = "item-announcement"
  note          = "linked from #51333, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2025/12/bedrock-reinforcement-fine-tuning-66-base-models",
  ]
}

case "item-ann-bedrock-2026-10-20" {
  item          = "aws-sdk-go-v2/bedrock/release-2026-10-20"
  kind          = "item-announcement"
  note          = "linked from #51034, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/10/bedrock-guardrails-grounding-standard",
  ]
}

case "item-ann-bedrockagent-2026-12-01" {
  item          = "aws-sdk-go-v2/bedrockagent/release-2026-12-01"
  kind          = "item-announcement"
  note          = "linked from #51482, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-simplifies-tip-iam-analytics-and-storage",
  ]
}

case "item-ann-bedrockagentcorecontrol-2026-10-22" {
  item          = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-10-22"
  kind          = "item-announcement"
  note          = "linked from #50998, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/10/agentcore-gateway-invokemodel-fallback",
  ]
}

case "item-ann-bedrockagentcorecontrol-2026-11-10" {
  item          = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-11-10"
  kind          = "item-announcement"
  note          = "linked from #51142, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/new-agentcore-runtime-default",
  ]
}

case "item-ann-bedrockagentcorecontrol-2026-11-30" {
  item          = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-11-30"
  kind          = "item-announcement"
  note          = "linked from #51424, decided created; the match is right for another feature of the notes, judged 2026-12-04"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/agentcore-runtime-x86-support",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/agentcore-payments-agentic-e-commerce",
  ]
}

case "item-ann-bedrockagentcorecontrol-2026-12-01-2" {
  item          = "aws-sdk-go-v2/bedrockagentcorecontrol/release-2026-12-01.2"
  kind          = "item-announcement"
  note          = "linked from #51519, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/12/agentcore-policy-3-p-guardrails",
    "https://aws.amazon.com/about-aws/whats-new/2026/12/aws-iam-agent-workload-identity",
  ]
}

case "item-ann-budgets-2026-12-01-2" {
  item          = "aws-sdk-go-v2/budgets/release-2026-12-01.2"
  kind          = "item-announcement"
  note          = "linked from #51527, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/12/ai-cost-governance",
  ]
}

case "item-ann-cleanrooms-2026-10-20" {
  item          = "aws-sdk-go-v2/cleanrooms/release-2026-10-20"
  kind          = "item-announcement"
  note          = "linked from #51037, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/10/aws-clean-rooms-supports-databricks",
  ]
}

case "item-ann-cloudextensions-2026-11-29" {
  item          = "aws-sdk-go-v2/cloudextensions/release-2026-11-29"
  kind          = "item-announcement"
  note          = "linked from #51425, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/systems-manager-cloud-extensions-ga",
  ]
}

case "item-ann-cloudfront-2026-11-19" {
  item          = "aws-sdk-go-v2/cloudfront/release-2026-11-19"
  kind          = "item-announcement"
  note          = "linked from #51160, decided duplicate"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/cloudfront-domain-moves-distribution-tenants",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/cloudfront-ip-based-routing-connection-logging",
  ]
}

case "item-ann-cloudwatch-2026-11-27" {
  item          = "aws-sdk-go-v2/cloudwatch/release-2026-11-27"
  kind          = "item-announcement"
  note          = "linked from #51428, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-cloudwatch-opentelemetry-enrichment",
  ]
}

case "item-ann-cognitoidentityprovider-2026-11-13" {
  item          = "aws-sdk-go-v2/cognitoidentityprovider/release-2026-11-13"
  kind          = "item-announcement"
  note          = "linked from #51166, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/cognito-dynamic-client-registration",
  ]
}

case "item-ann-cognitoidentityprovider-2026-11-19" {
  item          = "aws-sdk-go-v2/cognitoidentityprovider/release-2026-11-19"
  kind          = "item-announcement"
  note          = "linked from #51167, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/cognito-client-id-metadata-documents",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/cognito-secrets-manager-integration",
  ]
}

case "item-ann-configservice-2026-11-17" {
  item          = "aws-sdk-go-v2/configservice/release-2026-11-17"
  kind          = "item-announcement"
  note          = "linked from #51116, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-config-managed-conformance-packs",
  ]
}

case "item-ann-connecthealth-2026-03-05" {
  item          = "aws-sdk-go-v2/connecthealth/release-2026-03-05"
  kind          = "item-announcement"
  note          = "linked from #51337, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/03/amazon-connect-health-agentic-ai-healthcare",
  ]
}

case "item-ann-context-2026-12-01-2" {
  item          = "aws-sdk-go-v2/context/release-2026-12-01.2"
  kind          = "item-announcement"
  note          = "linked from #51535, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/12/aws-context-is-now-generally-available",
  ]
}

case "item-ann-continuum-2026-12-01-2" {
  item          = "aws-sdk-go-v2/continuum/release-2026-12-01.2"
  kind          = "item-announcement"
  note          = "linked from #51531, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/12/continuum-software-supply-chain-preview",
  ]
}

case "item-ann-credentialbroker-2026-11-29" {
  item          = "aws-sdk-go-v2/credentialbroker/release-2026-11-29"
  kind          = "item-announcement"
  note          = "linked from #51437, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-iam-credential-broker-preview",
  ]
}

case "item-ann-credentialbrokercontrol-2026-11-29" {
  item          = "aws-sdk-go-v2/credentialbrokercontrol/release-2026-11-29"
  kind          = "item-announcement"
  note          = "linked from #51434, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-iam-credential-broker-preview",
  ]
}

case "item-ann-customerprofiles-2026-11-30" {
  item          = "aws-sdk-go-v2/customerprofiles/release-2026-11-30"
  kind          = "item-announcement"
  note          = "linked from #51440, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/connect-predictive-intent-signals",
  ]
}

case "item-ann-dlm-2026-12-01" {
  item          = "aws-sdk-go-v2/dlm/release-2026-12-01"
  kind          = "item-announcement"
  note          = "linked from #51481, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/ebs-multi-az-volumes",
  ]
}

case "item-ann-dsql-2026-11-16" {
  item          = "aws-sdk-go-v2/dsql/release-2026-11-16"
  kind          = "item-announcement"
  note          = "linked from #51095, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aurora-dsql-statement-statistics",
  ]
}

case "item-ann-dynamodb-2026-09-30" {
  item          = "aws-sdk-go-v2/dynamodb/release-2026-09-30"
  kind          = "item-announcement"
  note          = "linked from #51172, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/10/amazon-dynamodb-introduces-filtered-export",
  ]
}

case "item-ann-dynamodb-2026-10-20" {
  item          = "aws-sdk-go-v2/dynamodb/release-2026-10-20"
  kind          = "item-announcement"
  note          = "linked from #50616, decided duplicate"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/10/dynamodb-global-tables-disassociate",
  ]
}

case "item-ann-ec2-2025-11-21" {
  item          = "aws-sdk-go-v2/ec2/release-2025-11-21"
  kind          = "item-announcement"
  note          = "linked from #51346, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2025/11/amazon-ec2-interruptible-capacity-reservations",
  ]
}

case "item-ann-ec2-2026-09-28" {
  item          = "aws-sdk-go-v2/ec2/release-2026-09-28"
  kind          = "item-announcement"
  note          = "linked from #51133, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/10/aws-client-vpn-device-posture",
  ]
}

case "item-ann-ec2-2026-10-22" {
  item          = "aws-sdk-go-v2/ec2/release-2026-10-22"
  kind          = "item-announcement"
  note          = "linked from #50613, decided duplicate"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/10/aws-transit-gateway-cloud-wan-1-1-nat",
  ]
}

case "item-ann-ec2-2026-11-13" {
  item          = "aws-sdk-go-v2/ec2/release-2026-11-13"
  kind          = "item-announcement"
  note          = "linked from #51099, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/networking-flexible-cost-allocation",
  ]
}

case "item-ann-ec2-2026-11-16" {
  item          = "aws-sdk-go-v2/ec2/release-2026-11-16"
  kind          = "item-announcement"
  note          = "linked from #51061, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/ebs-snapshots-associate-kms-keys",
  ]
}

case "item-ann-ec2-2026-11-29" {
  item          = "aws-sdk-go-v2/ec2/release-2026-11-29"
  kind          = "item-announcement"
  note          = "linked from #51444, decided created; the match is right for another feature of the notes, judged 2026-12-04"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/announces-amazon-ec2-at-the-edge-preview",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-vpc-sse-connect-ga",
  ]
}

case "item-ann-ec2-2026-12-01" {
  item          = "aws-sdk-go-v2/ec2/release-2026-12-01"
  kind          = "item-announcement"
  note          = "linked from #51476, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/ebs-adaptive-volumes",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/ebs-multi-az-volumes",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/ebs-trim-command-all-volume-types",
  ]
}

case "item-ann-ecr-2026-11-30" {
  item          = "aws-sdk-go-v2/ecr/release-2026-11-30"
  kind          = "item-announcement"
  note          = "linked from #51445, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-ecr-public-premium-content",
  ]
}

case "item-ann-ecrpublic-2026-11-30" {
  item          = "aws-sdk-go-v2/ecrpublic/release-2026-11-30"
  kind          = "item-announcement"
  note          = "linked from #51446, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-ecr-public-premium-content",
  ]
}

case "item-ann-eks-2026-08-19" {
  item          = "aws-sdk-go-v2/eks/release-2026-08-19"
  kind          = "item-announcement"
  note          = "linked from #51314, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/08/amazon-eks-certificate-authority-ca-rotation-automated-lifecycle-management",
  ]
}

case "item-ann-eks-2026-12-01-2" {
  item          = "aws-sdk-go-v2/eks/release-2026-12-01.2"
  kind          = "item-announcement"
  note          = "linked from #51518, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/12/aws-iam-agent-workload-identity",
    "https://aws.amazon.com/about-aws/whats-new/2026/12/eks-supports-iam-for-agents-preview",
  ]
}

case "item-ann-elasticache-2026-11-17" {
  item          = "aws-sdk-go-v2/elasticache/release-2026-11-17"
  kind          = "item-announcement"
  note          = "linked from #51117, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/dynamodb-caching-elasticache",
  ]
}

case "item-ann-elasticloadbalancingv2-2026-11-19" {
  item          = "aws-sdk-go-v2/elasticloadbalancingv2/release-2026-11-19"
  kind          = "item-announcement"
  note          = "linked from #51151, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/network-load-balancer-mtls",
  ]
}

case "item-ann-elbproxy-2026-11-25" {
  item          = "aws-sdk-go-v2/elbproxy/release-2026-11-25"
  kind          = "item-announcement"
  note          = "linked from #51447, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/elastic-load-balancing-for-envoy-generally-available",
  ]
}

case "item-ann-elementalinference-2026-05-27" {
  item          = "aws-sdk-go-v2/elementalinference/release-2026-05-27"
  kind          = "item-announcement"
  note          = "linked from #51323, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/05/elemental-inference-subtitles",
  ]
}

case "item-ann-emr-2026-11-29" {
  item          = "aws-sdk-go-v2/emr/release-2026-11-29"
  kind          = "item-announcement"
  note          = "linked from #51450, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-emr-system-tables",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-expands-system-tables-20-services",
  ]
}

case "item-ann-fsx-2026-11-23" {
  item          = "aws-sdk-go-v2/fsx/release-2026-11-23"
  kind          = "item-announcement"
  note          = "linked from #51279, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-fsx-for-netapp-ontap-additional-resources",
  ]
}

case "item-ann-gamelift-2026-03-04" {
  item          = "aws-sdk-go-v2/gamelift/release-2026-03-04"
  kind          = "item-announcement"
  note          = "linked from #51334, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/03/amazon-gamelift-servers-ddos-protection",
  ]
}

case "item-ann-gamelift-2026-11-10" {
  item          = "aws-sdk-go-v2/gamelift/release-2026-11-10"
  kind          = "item-announcement"
  note          = "linked from #51176, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/gamelift-game-session-insights",
  ]
}

case "item-ann-glue-2025-12-01" {
  item          = "aws-sdk-go-v2/glue/release-2025-12-01"
  kind          = "item-announcement"
  note          = "linked from #51342, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2025/11/aws-glue-apache-iceberg-based-materialized-views",
  ]
}

case "item-ann-glue-2026-11-05" {
  item          = "aws-sdk-go-v2/glue/release-2026-11-05"
  kind          = "item-announcement"
  note          = "linked from #51140, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/glue-spark-auto-upgrades",
  ]
}

case "item-ann-glue-2026-11-29" {
  item          = "aws-sdk-go-v2/glue/release-2026-11-29"
  kind          = "item-announcement"
  note          = "linked from #51439, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-glue-61-lower-costs-lineage-iceberg",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-glue-data-catalog-lineage",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-glue-data-catalog-third-party-catalog-integrations",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-iam-credential-broker-preview",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/sagemaker-ai-asset-cataloging",
  ]
}

case "item-ann-iam-2026-08-12" {
  item          = "aws-sdk-go-v2/iam/release-2026-08-12"
  kind          = "item-announcement"
  note          = "linked from #51321, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/08/aws-iam-role-manager",
  ]
}

case "item-ann-iam-2026-12-01-2" {
  item          = "aws-sdk-go-v2/iam/release-2026-12-01.2"
  kind          = "item-announcement"
  note          = "linked from #51512, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/12/aws-iam-agent-workload-identity",
  ]
}

case "item-ann-inspector2-2026-11-20" {
  item          = "aws-sdk-go-v2/inspector2/release-2026-11-20"
  kind          = "item-announcement"
  note          = "linked from #51454, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/inspector-runtime-reachability",
  ]
}

case "item-ann-ivs-2026-04-22" {
  item          = "aws-sdk-go-v2/ivs/release-2026-04-22"
  kind          = "item-announcement"
  note          = "linked from #51330, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/04/amazon-ivs-low-latency-streaming-server-side-ad-insertion",
  ]
}

case "item-ann-kafka-2026-08-24" {
  item          = "aws-sdk-go-v2/kafka/release-2026-08-24"
  kind          = "item-announcement"
  note          = "linked from #51174, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/08/amazon-msk-replicator-OAuth-support",
  ]
}

case "item-ann-kafkaconnect-2026-10-22" {
  item          = "aws-sdk-go-v2/kafkaconnect/release-2026-10-22"
  kind          = "item-announcement"
  note          = "linked from #51000, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/10/amazon-msk-connect-pause-resume",
  ]
}

case "item-ann-kinesis-2026-11-17" {
  item          = "aws-sdk-go-v2/kinesis/release-2026-11-17"
  kind          = "item-announcement"
  note          = "linked from #51120, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/kinesis-data-streams-queues",
  ]
}

case "item-ann-kinesisvideo-2025-11-21" {
  item          = "aws-sdk-go-v2/kinesisvideo/release-2025-11-21"
  kind          = "item-announcement"
  note          = "linked from #51340, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2025/11/amazon-kinesis-video-streams-warm-storage-tier",
  ]
}

case "item-ann-lakeformation-2026-12-01" {
  item          = "aws-sdk-go-v2/lakeformation/release-2026-12-01"
  kind          = "item-announcement"
  note          = "linked from #51483, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-simplifies-tip-iam-analytics-and-storage",
  ]
}

case "item-ann-lambda-2026-11-16" {
  item          = "aws-sdk-go-v2/lambda/release-2026-11-16"
  kind          = "item-announcement"
  note          = "linked from #51046, decided duplicate"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-lambda-gpu-managed-instances",
  ]
}

case "item-ann-lambdamicrovms-2026-11-20" {
  item          = "aws-sdk-go-v2/lambdamicrovms/release-2026-11-20"
  kind          = "item-announcement"
  note          = "linked from #51264, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/lambda-microvms-customer-managed-keys",
  ]
}

case "item-ann-mediaconnect-2026-10-26" {
  item          = "aws-sdk-go-v2/mediaconnect/release-2026-10-26"
  kind          = "item-announcement"
  note          = "linked from #51060, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/10/mediaconnect-cross-account-endpoints",
  ]
}

case "item-ann-medialive-2026-02-24" {
  item          = "aws-sdk-go-v2/medialive/release-2026-02-24"
  kind          = "item-announcement"
  note          = "linked from #51335, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/02/aws-elemental-inference-generally-avail",
  ]
}

case "item-ann-medialive-2026-05-27" {
  item          = "aws-sdk-go-v2/medialive/release-2026-05-27"
  kind          = "item-announcement"
  note          = "linked from #51320, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/05/elemental-inference-subtitles",
  ]
}

case "item-ann-medialive-2026-11-20" {
  item          = "aws-sdk-go-v2/medialive/release-2026-11-20"
  kind          = "item-announcement"
  note          = "linked from #51455, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/medialive-embedded-captions",
  ]
}

case "item-ann-mediatailor-2026-05-05" {
  item          = "aws-sdk-go-v2/mediatailor/release-2026-05-05"
  kind          = "item-announcement"
  note          = "linked from #51332, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/05/aws-elemental-mediatailor-monetization-functions",
  ]
}

case "item-ann-neptunegraph-2026-11-27" {
  item          = "aws-sdk-go-v2/neptunegraph/release-2026-11-27"
  kind          = "item-announcement"
  note          = "linked from #51456, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-neptune-graph-sessions-generally-available",
  ]
}

case "item-ann-networkfirewall-2026-11-10" {
  item          = "aws-sdk-go-v2/networkfirewall/release-2026-11-10"
  kind          = "item-announcement"
  note          = "linked from #50990, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/network-firewall-launches-ngfw-policy",
  ]
}

case "item-ann-networkfirewall-2026-11-13" {
  item          = "aws-sdk-go-v2/networkfirewall/release-2026-11-13"
  kind          = "item-announcement"
  note          = "linked from #49288, decided duplicate"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/08/aws-network-firewall-forward-proxy-preview",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/network-firewall-proxy-nat-gateway",
  ]
}

case "item-ann-networkmanager-2026-11-29" {
  item          = "aws-sdk-go-v2/networkmanager/release-2026-11-29"
  kind          = "item-announcement"
  note          = "linked from #51441, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-vpc-sse-connect-ga",
  ]
}

case "item-ann-networksecuritymanager-2026-11-20" {
  item          = "aws-sdk-go-v2/networksecuritymanager/release-2026-11-20"
  kind          = "item-announcement"
  note          = "linked from #51266, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/network-firewall-automated-internet",
  ]
}

case "item-ann-novaact-2025-12-02" {
  item          = "aws-sdk-go-v2/novaact/release-2025-12-02"
  kind          = "item-announcement"
  note          = "linked from #51343, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2025/12/build-automate-production-ui-workflows-nova-act",
  ]
}

case "item-ann-omics-2026-03-27" {
  item          = "aws-sdk-go-v2/omics/release-2026-03-27"
  kind          = "item-announcement"
  note          = "linked from #51338, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/03/aws-healthomics-vpc-connected-workflows",
  ]
}

case "item-ann-opensearch-2026-11-27" {
  item          = "aws-sdk-go-v2/opensearch/release-2026-11-27"
  kind          = "item-announcement"
  note          = "linked from #51463, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-opensearch-service-publish-s3-tables",
  ]
}

case "item-ann-opensearchserverless-2025-12-02" {
  item          = "aws-sdk-go-v2/opensearchserverless/release-2025-12-02"
  kind          = "item-announcement"
  note          = "linked from #51341, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2025/12/amazon-opensearch-service-gpu-accelerated-auto-optimized-vector-indexes",
  ]
}

case "item-ann-opensearchserverless-2026-10-22" {
  item          = "aws-sdk-go-v2/opensearchserverless/release-2026-10-22"
  kind          = "item-announcement"
  note          = "linked from #50991, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/10/amazon-opensearch-intelligent-ingestion-logs-documents-s3",
  ]
}

case "item-ann-payments-2026-11-20" {
  item          = "aws-sdk-go-v2/payments/release-2026-11-20"
  kind          = "item-announcement"
  note          = "linked from #51198, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-billing-cost-management-apis-payment-status",
  ]
}

case "item-ann-polly-2026-11-19" {
  item          = "aws-sdk-go-v2/polly/release-2026-11-19"
  kind          = "item-announcement"
  note          = "linked from #51154, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-polly-now-supports-voice-cloning",
  ]
}

case "item-ann-quicksight-2026-10-01" {
  item          = "aws-sdk-go-v2/quicksight/release-2026-10-01"
  kind          = "item-announcement"
  note          = "linked from #51178, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/09/quick-hierarchy-filter",
  ]
}

case "item-ann-rds-2026-02-17" {
  item          = "aws-sdk-go-v2/rds/release-2026-02-17"
  kind          = "item-announcement"
  note          = "linked from #51336, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/02/amazon-aurora-server-side-encryption-at-rest",
  ]
}

case "item-ann-rds-2026-10-20" {
  item          = "aws-sdk-go-v2/rds/release-2026-10-20"
  kind          = "item-announcement"
  note          = "linked from #50989, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/10/amazon-aurora-rds-on-demand-capacity-reservations",
  ]
}

case "item-ann-rds-2026-11-19" {
  item          = "aws-sdk-go-v2/rds/release-2026-11-19"
  kind          = "item-announcement"
  note          = "linked from #51156, decided created; the match is right for another feature of the notes, judged 2026-12-04"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aurora-move-clusters-to-different-vpc",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/rds-oracle-primary-endpoint-v2",
  ]
}

case "item-ann-rds-2026-12-02" {
  item          = "aws-sdk-go-v2/rds/release-2026-12-02"
  kind          = "item-announcement"
  note          = "linked from #51539, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/12/amazon-aurora-data-groups",
    "https://aws.amazon.com/about-aws/whats-new/2026/12/announcing-database-cluster-groups-amazon-aurora-mysql-preview",
    "https://aws.amazon.com/about-aws/whats-new/2026/12/aurora-postgresql-branching-preview",
    "https://aws.amazon.com/about-aws/whats-new/2026/12/aurora-postgresql-s3-tables-preview",
  ]
}

case "item-ann-redshift-2026-11-29" {
  item          = "aws-sdk-go-v2/redshift/release-2026-11-29"
  kind          = "item-announcement"
  note          = "linked from #51457, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-simplifies-tip-iam-analytics-and-storage",
  ]
}

case "item-ann-redshiftserverless-2026-11-29" {
  item          = "aws-sdk-go-v2/redshiftserverless/release-2026-11-29"
  kind          = "item-announcement"
  note          = "linked from #51458, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/aws-simplifies-tip-iam-analytics-and-storage",
  ]
}

case "item-ann-redshiftserverless-2026-12-01-2" {
  item          = "aws-sdk-go-v2/redshiftserverless/release-2026-12-01.2"
  kind          = "item-announcement"
  note          = "linked from #51529, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/12/redshift-serverless-express-configuration",
  ]
}

case "item-ann-rolesanywhere-2026-11-13" {
  item          = "aws-sdk-go-v2/rolesanywhere/release-2026-11-13"
  kind          = "item-announcement"
  note          = "linked from #51299, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/iam-roles-anywhere-alias",
  ]
}

case "item-ann-route53-2026-11-19" {
  item          = "aws-sdk-go-v2/route53/release-2026-11-19"
  kind          = "item-announcement"
  note          = "linked from #51152, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/route-53-private-endpoint-health-checks",
  ]
}

case "item-ann-route53-2026-11-20" {
  item          = "aws-sdk-go-v2/route53/release-2026-11-20"
  kind          = "item-announcement"
  note          = "linked from #51262, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/route-53-affinity-routing",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/route-53-offers-advanced-hosted-zones",
    "https://aws.amazon.com/about-aws/whats-new/2026/11/route-53-public-dns-fallback",
  ]
}

case "item-ann-s3-2026-11-18" {
  item          = "aws-sdk-go-v2/s3/release-2026-11-18"
  kind          = "item-announcement"
  note          = "linked from #51121, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-s3-replication-exclusions-multi-region-key-resolution",
  ]
}

case "item-ann-s3tables-2026-11-29" {
  item          = "aws-sdk-go-v2/s3tables/release-2026-11-29"
  kind          = "item-announcement"
  note          = "linked from #51459, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-s3-storage-lens-supports-s3-tables-metrics",
  ]
}

case "item-ann-s3vectors-2026-11-16" {
  item          = "aws-sdk-go-v2/s3vectors/release-2026-11-16"
  kind          = "item-announcement"
  note          = "linked from #51094, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/s3-vectors-hybrid-search",
  ]
}

case "item-ann-sagemaker-2026-10-30" {
  item          = "aws-sdk-go-v2/sagemaker/release-2026-10-30"
  kind          = "item-announcement"
  note          = "linked from #51138, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/10/sagemaker-gpu-partitioning",
  ]
}

case "item-ann-sagemaker-2026-11-30" {
  item          = "aws-sdk-go-v2/sagemaker/release-2026-11-30"
  kind          = "item-announcement"
  note          = "linked from #51460, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/sagemaker-ai-optimizer-agent-guided",
  ]
}

case "item-ann-secretsmanager-2026-11-12" {
  item          = "aws-sdk-go-v2/secretsmanager/release-2026-11-12"
  kind          = "item-announcement"
  note          = "linked from #51020, decided duplicate"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/secrets-manager-cross-account",
  ]
}

case "item-ann-securityhub-2026-11-17" {
  item          = "aws-sdk-go-v2/securityhub/release-2026-11-17"
  kind          = "item-announcement"
  note          = "linked from #51122, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/security-hub-gcp",
  ]
}

case "item-ann-sesv2-2026-07-20" {
  item          = "aws-sdk-go-v2/sesv2/release-2026-07-20"
  kind          = "item-announcement"
  note          = "linked from #51318, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/07/amazon-ses-pricing-plans",
  ]
}

case "item-ann-signin-2026-06-10" {
  item          = "aws-sdk-go-v2/signin/release-2026-06-10"
  kind          = "item-announcement"
  note          = "linked from #51322, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/06/aws-sign-in",
  ]
}

case "item-ann-ssm-2026-07-07" {
  item          = "aws-sdk-go-v2/ssm/release-2026-07-07"
  kind          = "item-announcement"
  note          = "linked from #51319, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/06/aws-systems-manager-multicloud-vm",
  ]
}

case "item-ann-sts-2026-11-19" {
  item          = "aws-sdk-go-v2/sts/release-2026-11-19"
  kind          = "item-announcement"
  note          = "linked from #51203, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/sts-getscopedcredentials",
  ]
}

case "item-ann-sts-2026-12-01-2" {
  item          = "aws-sdk-go-v2/sts/release-2026-12-01.2"
  kind          = "item-announcement"
  note          = "linked from #51517, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/12/aws-iam-agent-workload-identity",
  ]
}

case "item-ann-textract-2026-11-20" {
  item          = "aws-sdk-go-v2/textract/release-2026-11-20"
  kind          = "item-announcement"
  note          = "linked from #51188, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/textract-insights-ga",
  ]
}

case "item-ann-workspaces-2026-08-18" {
  item          = "aws-sdk-go-v2/workspaces/release-2026-08-18"
  kind          = "item-announcement"
  note          = "linked from #51313, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/08/nested-virtualization-workspaces",
  ]
}

case "item-ann-workspaces-2026-11-29" {
  item          = "aws-sdk-go-v2/workspaces/release-2026-11-29"
  kind          = "item-announcement"
  note          = "linked from #51462, decided created"
  announcements = [
    "https://aws.amazon.com/about-aws/whats-new/2026/11/amazon-workspaces-agentic-preview",
  ]
}
