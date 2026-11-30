# You need the IAM policy so the AWS Load Balancer Controller can create and manage your NLB. 
# GitHub is where the controller’s maintainers publish the official policy JSON. 
# The data "http" block downloads that file for Terraform to attach to the controller’s role.

# The download is optional. You can save the official JSON as modules/eks_ingress/iam_policy.json and use:
# policy = file("${path.module}/iam_policy.json")

data "http" "controller_policy" {
  url = "https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/${local.controller_iam_tag}/docs/install/iam_policy.json"
}
