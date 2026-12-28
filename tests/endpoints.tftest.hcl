mock_provider "aws" {}

run "endpoint_contract" {
  command = plan
  variables {
    vpc_id = "vpc-0123456789abcdef0"
    route_table_ids = ["rtb-0123456789abcdef0"]
    subnet_ids = ["subnet-0123456789abcdef0"]
    app_sg_id = "sg-0123456789abcdef0"
  }
  assert {
    condition = (
      aws_vpc_endpoint.s3.vpc_endpoint_type == "Gateway" &&
      contains(aws_vpc_endpoint.s3.route_table_ids, var.route_table_ids[0]) &&
      aws_vpc_endpoint.secrets.vpc_endpoint_type == "Interface" &&
      aws_vpc_endpoint.secrets.private_dns_enabled &&
      contains(aws_vpc_endpoint.secrets.subnet_ids, var.subnet_ids[0]) &&
      aws_vpc_security_group_ingress_rule.https.from_port == 443 &&
      aws_vpc_security_group_ingress_rule.https.to_port == 443 &&
      aws_vpc_security_group_ingress_rule.https.referenced_security_group_id == var.app_sg_id
    )
    error_message = "Expected gateway route, private DNS, interface subnet and HTTPS source."
  }
}
