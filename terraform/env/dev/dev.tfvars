project_id = "project-3e813300-3d52-4dd3-b85"

region = "us-central1"

env = "dev"

web_size = 2

subnets = {
  web = {
    cidr = "10.10.1.0/24"
  }

  app = {
    cidr = "10.10.2.0/24"
  }
}
