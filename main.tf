resource "aws_s3_bucket" "bronze" {
  bucket = var.bucket-bronze
}
resource "aws_s3_bucket" "silver" {
  bucket = var.bucket-silver
}
resource "aws_s3_bucket" "gold" {
  bucket = var.bucket-gold
}

resource "aws_iam_role" "lambda" {
  name               = "lambda_role"
  assume_role_policy = data.aws_iam_policy_document.trust.json
}

data "aws_iam_policy_document" "s3_access" {
  statement {
    effect  = "Allow"
    actions = ["s3:*"]

    resources = [aws_s3_bucket.bronze.arn, "${aws_s3_bucket.bronze.arn}/*"]
  }
}
data "aws_iam_policy_document" "trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role_policy" "lambda_s3" {
  name   = "write_to_bronze"
  role   = aws_iam_role.lambda.id
  policy = data.aws_iam_policy_document.s3_access.json
}

resource "aws_iam_role_policy_attachment" "logging" {
  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "ingestion" {
  function_name = "bronze-ingestion"
  role          = aws_iam_role.lambda.arn
  runtime       = "python3.12"
  handler       = "ingest.lambda_handler"

  filename         = "${path.module}/ingest.zip"
  source_code_hash = filebase64sha256("${path.module}/ingest.zip")
  layers           = [aws_lambda_layer_version.requests.arn]
  timeout          = 30
}
resource "aws_lambda_layer_version" "requests" {
  layer_name               = "request-lib"
  filename                 = "${path.module}/layer/requests-layer.zip"
  source_code_hash         = filebase64sha256("${path.module}/layer/requests-layer.zip")
  compatible_runtimes      = ["python3.15"]
  compatible_architectures = ["x86_64"]
}
