# Terraform 4 — My Learning Notes

**Session date:** 13–14 December 2026 (late-night session)
**Branch:** `terraform4`
**Project folder:** `terraform4/`

> These are my own beginner notes. I wrote them after looking back at the files in
> this folder and my Git history, so they describe what is actually in the project.

---

## 1. What this session was about

In this session I created a new Terraform project called `terraform4` to practise
using **Terraform modules** on AWS.

The project builds one Ubuntu EC2 server in a public subnet. The server starts
Docker by itself and runs a web app called **Rackula** on port `8080`. I also set
up an IAM role so I can connect to the server using AWS Systems Manager (SSM)
instead of SSH keys.

Terraform is a tool that lets me describe cloud infrastructure in text files, and
then creates, changes or deletes that infrastructure for me.

---

## 2. What I did in this session

Based on the files, file timestamps and my shell history, these are the main
things I did:

1. Created and switched to a new Git branch called `terraform4`.
2. Created a new folder called `terraform4`.
3. Wrote the Terraform configuration files for the network, security group,
   IAM role, EC2 server and outputs.
4. Wrote a `userdata.sh` script to install Docker and start the Rackula app when
   the server boots.
5. Added an `index.html` student card file.
6. Added a `.gitignore` file for Terraform files.
7. Ran `terraform fmt`, `terraform init`, `terraform validate`, `terraform plan`,
   `terraform apply -auto-approve`, and finally `terraform destroy -auto-approve`.
8. Also pulled the Terraform MCP server Docker image and added an `opencode.json`
   file so my AI assistant could look up Terraform documentation.

### Git status

At the time of writing, the whole `terraform4` folder is still **untracked** in Git.
I created the branch, but I have not committed or pushed this project yet.

```
?? terraform4/
```

That means the work exists on my laptop, but it is not saved in a Git commit.

---

## 3. What I changed compared with `terraform3`

I looked at my previous `terraform3` project to compare. The new `terraform4`
project is simpler in some ways:

| `terraform3` | `terraform4` |
|---|---|
| Public EC2 and private EC2 | Only one public EC2 |
| Public and private subnets | Only a public subnet |
| NAT gateway enabled | NAT gateway disabled |
| Cloudflare tunnel on the private server | No Cloudflare tunnel |
| IAM instance profile looked up with a `data` block | IAM role and instance profile created by me |
| Nginx on port `80` | Rackula on port `8080` |
| `version = "~> 6.0"` for modules | Exact module versions like `6.9.0` and `6.4.1` |

So this session looks like a smaller, single-server setup for the Rackula app.
The private networking and tunnel parts from `terraform3` are not in this version.

---

## 4. My project files and what they do

### `providers.tf`

This file tells Terraform which version of Terraform and which AWS provider to use.
It also configures the **remote backend**.

```hcl
terraform {
  required_version = ">= 1.15"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }

  backend "s3" {
    bucket       = "devopsbootcamp-adam-2026-820567439500-ap-southeast-1-an"
    key          = "terraform4/terraform.tfstate"
    region       = "ap-southeast-1"
    use_lockfile = true
  }
}
```

Things I learned here:

- **Provider**: the plugin Terraform uses to talk to AWS.
- **Backend**: where Terraform keeps its `terraform.tfstate` file. The state file
  is Terraform's record of what it has already created.
- **S3 backend**: I store the state in an S3 bucket instead of only on my laptop.
  This is useful because the state is not lost if my laptop is lost, and a team
  can share it.
- **`use_lockfile = true`**: this makes S3 lock the state file while Terraform is
  running, so two people cannot change the same state at the same time. This is
  newer than the old DynamoDB locking method, so I did not need a DynamoDB table.
- **`key = "terraform4/terraform.tfstate"`**: each project gets its own state file
  inside the same bucket. `terraform3` uses a different key, so the two projects
  do not overwrite each other.

### `network.tf`

This file creates the network using the official VPC module.

```hcl
module "my_vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name = "tf-vpc-rackula"
  cidr = "10.20.0.0/16"
  azs  = ["ap-southeast-1a"]

  public_subnets = ["10.20.1.0/24"]

  map_public_ip_on_launch       = true
  enable_nat_gateway            = false
  manage_default_security_group = false
}
```

What these mean in simple terms:

- **VPC**: my own private network inside AWS. `10.20.0.0/16` is the range of IP
  addresses inside it.
- **Subnet**: a smaller section of the VPC. `10.20.1.0/24` is the public subnet.
- **AZ (Availability Zone)**: a data centre location inside a region. I used
  `ap-southeast-1a` (Singapore).
- **`map_public_ip_on_launch = true`**: instances launched in this subnet get a
  public IP address, so I can reach the web app from the internet.
- **`enable_nat_gateway = false`**: I do not have private subnets here, so I do
  not need a NAT gateway. A NAT gateway would let private servers reach the
  internet, but it also costs money.
- **Module**: a ready-made package of Terraform code. Instead of writing every
  VPC resource by hand, I used a module written by the Terraform AWS community.
  The `source` says where it comes from and `version` pins the version.

### `security.tf`

This file creates a security group using the official security-group module.

```hcl
ingress_rules = {
  rackula = {
    description = "Rackula web UI"
    cidr_ipv4   = "0.0.0.0/0"
    ip_protocol = "tcp"
    from_port   = 8080
    to_port     = 8080
  }
}
```

What I learned:

- A **security group** is like a firewall around the EC2 instance.
- **Ingress** means incoming traffic. I allowed TCP port `8080` from
  `0.0.0.0/0`, which means from anywhere on the internet.
- **Egress** means outgoing traffic. I allowed all outgoing traffic.
- This is fine for a learning app, but it is quite open. In a real project I
  would probably restrict the source IP address.

### `iam.tf`

This file creates the IAM role, attaches an AWS managed policy, and creates an
instance profile.

```hcl
resource "aws_iam_role" "ssm" {
  name               = "tf-rackula-ssm-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ssm" {
  name = "tf-rackula-ssm-profile"
  role = aws_iam_role.ssm.name
}
```

What this means:

- **IAM** is AWS's permissions system.
- A **role** is an identity that an AWS service can use. Here EC2 is allowed to
  use the role. The `assume_role_policy` says "EC2 is allowed to assume this
  role".
- **`AmazonSSMManagedInstanceCore`** is an AWS-managed policy. It gives the
  server the permissions it needs to talk to AWS Systems Manager (SSM).
- **SSM Session Manager** lets me open a terminal on the EC2 instance without
  opening port `22` or creating an SSH key. That is safer and simpler.
- An **instance profile** is the container AWS uses to pass an IAM role to an
  EC2 instance. The EC2 module needs the profile name, not just the role name.
- **`depends_on`** on the instance profile makes sure the policy is attached
  before the profile is created. This helps avoid a race condition.

In `terraform3` I looked up an existing profile with a `data` block. In
`terraform4` I create the role and profile myself, so the whole setup is managed
by this project.

### `ec2.tf`

This file finds the Ubuntu image and creates the EC2 instance with the official
EC2 module.

```hcl
data "aws_ami" "my_ami" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

module "my_server" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "6.4.1"

  name                   = "tf-rackula"
  ami                    = data.aws_ami.my_ami.id
  instance_type          = "t3.micro"
  subnet_id              = module.my_vpc.public_subnets[0]
  create_security_group  = false
  vpc_security_group_ids = [module.my_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.ssm.name

  user_data = file("${path.module}/userdata.sh")
  tags      = { Name = "tf-rackula" }
}
```

What I learned:

- **AMI** means Amazon Machine Image. It is the operating system template for the
  instance. The `data` block finds the newest Ubuntu 24.04 image from Canonical.
- **`instance_type = "t3.micro"`**: the size of the server. `t3.micro` is a small,
  cheap instance type.
- **`subnet_id`**: I take the first public subnet from the VPC module output.
  This is how one module passes information to another.
- **`create_security_group = false`**: I do not want the EC2 module to create its
  own security group, because I already made one in `security.tf`.
- **`vpc_security_group_ids`**: I attach my own security group to the instance.
- **`user_data`**: a script that runs the first time the instance starts. I used
  `file()` to read `userdata.sh` from this folder.
- **`path.module`**: the path of the current Terraform module. This makes the file
  path work even when Terraform is run from another folder.

### `userdata.sh`

This is the startup script for the server.

```bash
#!/bin/bash
set -euxo pipefail

curl -fsSL https://get.docker.com | sh

id ssm-user &>/dev/null || useradd -m ssm-user
usermod -aG docker ssm-user

mkdir -p /opt/rackula
cd /opt/rackula

curl -fsSL https://raw.githubusercontent.com/RackulaLives/Rackula/main/deploy/docker-compose.persist.yml -o docker-compose.yml
mkdir -p data && sudo chown 1001:1001 data
docker compose up -d
```

What it does:

- `set -euxo pipefail` makes the script stop if a command fails, and prints the
  commands while they run. This helps with debugging.
- The `curl ... | sh` line installs Docker using Docker's official install script.
- It creates an `ssm-user` and adds that user to the `docker` group, so the user
  can run Docker commands after logging in through SSM.
- It downloads the Rackula `docker-compose.persist.yml` file.
- It creates a `data` folder and gives it to user ID `1001`, which the container
  uses for persistent data.
- `docker compose up -d` starts the containers in the background.

One small thing I noticed: the script already runs as root when cloud-init runs
it, so the `sudo` in `sudo chown` is not really needed. It does not break
anything, it is just extra.

### `outputs.tf`

Outputs show useful values after Terraform runs.

```hcl
output "rackula_url" {
  value = "http://${module.my_server.public_ip}:8080"
}

output "server_id" {
  value = module.my_server.id
}

output "ssm_command" {
  value = "aws ssm start-session --target ${module.my_server.id}"
}
```

- `rackula_url` gives me the web address to open in a browser.
- `server_id` gives me the EC2 instance ID.
- `ssm_command` gives me the exact AWS CLI command to connect to the server
  through SSM.

### `index.html`

This is a simple "Student Card" page for the DevOps Bootcamp 2026, with my name,
role and cohort. It is a standalone HTML file.

I noticed that no Terraform file references `index.html`. The server's
`userdata.sh` downloads Rackula's `docker-compose.persist.yml` instead, so this
page is not deployed by the current configuration.

There is also a small HTML issue: the heading uses `&lt;Adam Idris&gt;`, which
shows the angle brackets on the page. The TODO comment asks me to replace
`<nama anda>` with my name, so it probably should just be `Adam Idris`.

### `.gitignore`

This is the standard Terraform `.gitignore` file. It ignores things like:

- the `.terraform/` folder (downloaded providers and modules),
- `*.tfstate` files (local state, which can contain sensitive values),
- `*.tfvars` files (may contain secrets),
- crash logs and local CLI config.

The `.terraform.lock.hcl` file is **not** ignored. That is good, because the lock
file records the exact provider version I used and should normally be committed.

### `.terraform.lock.hcl`

This file was created by `terraform init`. It locks the AWS provider to version
`6.75.0` and records checksums. This helps make sure everyone who runs this
project gets the same provider version.

---

## 5. AWS resources and modules I used

| Resource or module | What it is for |
|---|---|
| `terraform-aws-modules/vpc/aws` | Creates the VPC and public subnet |
| `terraform-aws-modules/security-group/aws` | Creates the firewall rules for port `8080` |
| `terraform-aws-modules/ec2-instance/aws` | Creates the EC2 server |
| `data "aws_ami"` | Finds the latest Ubuntu 24.04 image |
| `aws_iam_role` | Gives the EC2 instance permission to use SSM |
| `aws_iam_role_policy_attachment` | Attaches the SSM policy to the role |
| `aws_iam_instance_profile` | Lets the EC2 instance use the IAM role |
| S3 backend | Stores the Terraform state file in S3 |
| EC2 user data | Installs Docker and starts Rackula on first boot |

The main idea I practised: instead of writing every low-level resource, I used
community modules for the VPC, security group and EC2 instance, and connected
their outputs together.

---

## 6. Commands I ran

These are the commands I can see in my shell history for this project:

| Command | What it does |
|---|---|
| `docker pull hashicorp/terraform-mcp-server` | Downloads the Terraform MCP server Docker image |
| `terraform fmt` | Formats the `.tf` files so they follow the standard style |
| `terraform init` | Downloads providers and modules, and sets up the S3 backend |
| `terraform validate` | Checks that the configuration is valid without changing AWS |
| `terraform plan` | Shows what Terraform would create, change or delete |
| `terraform apply -auto-approve` | Creates the resources without asking for confirmation |
| `terraform destroy -auto-approve` | Deletes the resources without asking for confirmation |

I also ran Git commands to create the branch:

```bash
git checkout -b terraform4
mkdir terraform4
cd terraform4
```

`terraform apply` actually creates AWS resources, and those resources can cost
money. `terraform destroy` removes them again. I ran `destroy` at the end of the
session, so the resources from this test should no longer be running.

The `-auto-approve` flag skips the "yes/no" confirmation. It is convenient for
practice, but I should be careful with it, especially with `destroy`.

---

## 7. Other tools I used

### OpenCode and the Terraform MCP server

I added an `opencode.json` file in the bootcamp root folder:

```json
{
  "mcp": {
    "terraform": {
      "type": "local",
      "command": ["docker", "run", "-i", "--rm", "hashicorp/terraform-mcp-server"]
    }
  }
}
```

**MCP** stands for Model Context Protocol. It is a way to give an AI assistant
extra tools. The Terraform MCP server lets the assistant look up Terraform
provider and module information, which is helpful when I am not sure about a
resource or version.

The `docker run -i --rm` part starts the server in a temporary Docker container
and removes the container when it stops. I pulled the image with
`docker pull hashicorp/terraform-mcp-server` earlier in the session.

### Docker

Docker runs the Rackula containers on the EC2 server. The `userdata.sh` script
installs Docker and uses `docker compose` to start the app. I have used Docker in
earlier sessions, so this part was familiar.

---

## 8. What I learned

These are the main lessons I want to remember:

1. **Terraform files can be split by purpose.** I have separate files for
   providers, network, security, IAM, EC2 and outputs. This makes the project
   easier to read than one huge file.
2. **Modules save time.** The VPC, security group and EC2 modules create many
   resources for me. I only need to pass the important settings.
3. **Outputs connect modules.** For example,
   `module.my_vpc.public_subnets[0]` and `module.my_sg.id` let one module use
   values from another.
4. **IAM and SSM are useful for access.** With an IAM role and the SSM policy, I
   can connect without SSH keys or port `22`.
5. **User data is for first boot.** It is a good place to install packages and
   start an app, but I should remember it only runs when the instance is first
   created (unless I change the user data).
6. **State matters.** The state file is how Terraform knows what it manages. Using
   an S3 backend with `use_lockfile = true` is safer than keeping state only on my
   laptop.
7. **Plan before apply.** `terraform plan` shows what will happen. `terraform
   validate` catches syntax problems without touching AWS.
8. **Clean up after practice.** `terraform destroy` removes the resources so I do
   not keep paying for them.
9. **Versions can be pinned.** I used exact module versions and an exact provider
   version, plus a lock file, so the setup is more repeatable.
10. **A public port is a security decision.** Opening `8080` to `0.0.0.0/0` makes
    the app reachable from anywhere. For a real project, I should think about
    whether that is really what I want.

---

## 9. Mistakes and issues I noticed

These are things I found while reviewing my own work:

1. **`terraform4` is not committed yet.** Git shows the whole folder as
   untracked. The branch exists, but there is no commit for this project. I should
   commit it when I am happy with it.
2. **`index.html` is not used by Terraform.** It is in the project folder, but no
   `.tf` file or `userdata.sh` references it. It looks like an extra file from the
   student-card exercise, not part of the deployed app.
3. **The student card heading shows angle brackets.** `&lt;Adam Idris&gt;` will
   display as `<Adam Idris>` on the page. It should probably be plain
   `Adam Idris`.
4. **Port `8080` is open to the whole internet.** This is okay for a learning
   demo, but I should restrict it in a real setup.
5. **`sudo` is not needed in `userdata.sh`.** The script runs as root, so
   `sudo chown` works but the `sudo` is redundant.
6. **Many values are hard-coded.** The region, bucket name, CIDR blocks and
   instance type are written directly in the files. This is fine for learning. If
   I reuse this project, I could move them into `variables.tf`.
7. **I destroyed the infrastructure at the end.** That was intentional for cleanup,
   but it means the `rackula_url` output will not work until I apply again.

I am not sure if the missing `index.html` connection or the angle brackets were
actual mistakes from the exercise, but they are things I noticed and want to
check next time.

---

## 10. What I want to do next

- Commit the `terraform4` project to Git and push the branch.
- Run `terraform apply` again when I want to test Rackula, then `terraform output`
  to get the URL.
- Decide whether `index.html` should be deployed or removed.
- Maybe create a `variables.tf` file for the region, CIDRs and instance type.
- Try restricting the security group to my own IP address.
- Compare this project with `terraform3` again and write down when to use a
  private subnet and NAT gateway.

---

## Quick glossary

| Term | Simple meaning |
|---|---|
| Terraform | A tool for creating cloud infrastructure from code |
| Provider | A plugin that lets Terraform talk to a service like AWS |
| Module | A reusable package of Terraform code |
| Resource | One thing Terraform creates, like an EC2 instance |
| Data source | A way to read information from AWS without creating anything |
| State | Terraform's record of what it has created |
| Backend | Where the state file is stored |
| AMI | The operating system image used to start an EC2 instance |
| VPC | A private network inside AWS |
| Subnet | A smaller network inside a VPC |
| Security group | A firewall for AWS resources |
| IAM | AWS's permissions system |
| Instance profile | The container that passes an IAM role to an EC2 instance |
| SSM | AWS Systems Manager, used here to connect to the server without SSH |
| User data | A script that runs when an EC2 instance first starts |
| CIDR | A way to write an IP address range, like `10.20.0.0/16` |
