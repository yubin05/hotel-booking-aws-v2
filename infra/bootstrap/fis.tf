# 리전 드릴 "서울 통째로 차단" (11-29): AWS FIS가 서울 서브넷 네트워크 ACL을 잠시 바꿔 ALB · ECS · DB를 한꺼번에 끊는다.
# 실험은 drill/region.sh가 관리자로 만들고 지운다(서브넷은 매일 새로 생겨 템플릿을 상시로 두지 않음). 역할만 상시, 비용 0
resource "aws_iam_role" "fis" {
  name = "${local.project_name}-fis"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "fis.amazonaws.com" }
      Action    = "sts:AssumeRole"
      Condition = {
        StringEquals = { "aws:SourceAccount" = local.account_id }
        ArnLike      = { "aws:SourceArn" = "arn:aws:fis:${local.main_region}:${local.account_id}:experiment/*" }
      }
    }]
  })
}

# aws:network:disrupt-connectivity에 필요한 권한 묶음(NACL 만들기 · 바꿔 끼우기 · 지우기, FIS 태그 붙은 것만 수정)
resource "aws_iam_role_policy_attachment" "fis_network" {
  role       = aws_iam_role.fis.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSFaultInjectionSimulatorNetworkAccess"
}
