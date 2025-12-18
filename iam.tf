resource "aws_iam_role" "ec2_role" {
  name = "ec2-foo-uploader-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "ec2.amazonaws.com" }
      }
    ]
  })
}

data "aws_iam_policy_document" "s3_put_doc" {
  statement {
    sid    = "AllowPutToBucket"
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "s3:PutObjectTagging",
      "s3:AbortMultipartUpload",
    ]
    resources = [
      "${aws_s3_bucket.my_bucket.arn}/*"
    ]
  }

  statement {
    sid       = "AllowListBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.my_bucket.arn]
  }
}

resource "aws_iam_policy" "s3_put_policy" {
  name   = "ec2-foo-s3-put-policy"
  policy = data.aws_iam_policy_document.s3_put_doc.json
}

resource "aws_iam_role_policy_attachment" "attach_s3_put" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.s3_put_policy.arn
}


resource "aws_iam_role_policy_attachment" "attach_ssm" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}


resource "aws_iam_instance_profile" "ec2_profile" {
  name = "ec2-foo-uploader-profile"
  role = aws_iam_role.ec2_role.name
}