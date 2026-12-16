# Terraform Mastery: Learn It Through the Lighthouse Stack

This is a working course, not a page to skim. Its goal is to make you able to:

- explain Terraform clearly without hiding behind buzzwords;
- read every Terraform file in this repository;
- predict a plan before running it;
- make a change, validate it, test it, and defend it in review;
- diagnose common failures without randomly changing code;
- operate state and imports safely;
- know when **not** to apply.

The examples are tied to the Lighthouse stack in [`../terraform/`](../terraform/). Complete the labs in order. All early labs are local and must not contact or modify AWS.

## The rule that keeps you safe

Terraform is allowed to change real infrastructure. Never learn by experimenting against a production backend or account.

For local study, use a fresh clone/worktree that has never been initialized against production, and give the course its own Terraform data directory:

```bash
cd terraform
export TF_DATA_DIR="$(mktemp -d)"
terraform init -backend=false
terraform fmt -check -recursive
terraform validate
terraform test
```

`-backend=false` skips backend initialization, while the dedicated `TF_DATA_DIR` prevents reuse of backend metadata from an earlier initialization. The tests use a mocked AWS provider and do not create AWS resources. Never run `terraform apply` from the Lighthouse repository or against AWS during this course. The explicitly marked disposable `terraform_data` lab is the only exception; it has no provider and needs no AWS credentials.

Before any command that reads state—such as `terraform output`, `terraform state list`, or `terraform state pull`—stop and verify the current directory, `TF_DATA_DIR`, selected workspace, backend configuration, AWS account, and role. A read can still disclose production data.

## Your mastery path

| Level | You can... | Proof |
|---|---|---|
| 1. Reader | Explain HCL blocks, arguments, values, and references | Annotate one resource correctly |
| 2. Planner | Predict create/update/replace/destroy outcomes | Explain a saved plan before approval |
| 3. Contributor | Add an input, resource behavior, validation, and test | Open a reviewable change |
| 4. Operator | Work safely with backends, state, imports, and drift | Reconcile a controlled scenario |
| 5. Designer | Choose state boundaries, modules, lifecycle rules, and controls | Defend the design and failure modes |

Do not call yourself finished because the syntax looks familiar. You are finished when you can pass the practical exam near the end.

---

## 1. The Terraform mental model

Terraform continuously reconciles four things:

```text
Configuration       State             Provider/API        Real AWS
what you declare    what Terraform    how Terraform       what actually
in .tf files        says it owns      talks to AWS        exists now
       \                 |                  |                 /
        +----------------+---- terraform plan --------------+
                                  |
                                  v
                         proposed actions
```

### Configuration

The `.tf` files describe the desired managed infrastructure. They are not a script executed from top to bottom. Terraform loads all `.tf` files in one directory as one module and builds a dependency graph.

### Provider

The AWS provider supplies schemas and implements AWS API operations. Terraform Core understands configuration, state, planning, and graphs; the provider understands concepts such as an EC2 instance, VPC, security-group rule, and Route 53 record.

In this repository, [`versions.tf`](../terraform/versions.tf) declares the provider source and allowed version range. [`providers.tf`](../terraform/providers.tf) configures its Region, allowed account, and default tags.

### State

State is Terraform's ownership database. It maps a Terraform resource address such as:

```text
aws_instance.lighthouse
```

to a real remote object such as:

```text
i-0123456789abcdef0
```

State is not source code, a general AWS inventory, or a Lighthouse backup. It may contain sensitive values and must not be committed to Git. HashiCorp describes the central rule as one remote object being bound to one resource instance. See [the purpose of state](https://developer.hashicorp.com/terraform/language/state/purpose).

### Refresh

Before a normal plan, Terraform asks providers to read managed remote objects. That refresh lets it compare the last known state with current AWS. Refresh does not discover every unmanaged object in the account.

### Plan

A plan is a proposed reconciliation:

```text
desired configuration
        +
current refreshed state
        =
create / update / replace / destroy / no-op
```

A normal plan does not change AWS. A saved plan can contain sensitive data and must be protected.

### Apply

Apply executes an approved plan and updates state. If you apply a saved plan, Terraform performs the operations recorded in that plan. That is safer than silently generating a different plan at apply time.

### The sentence you should memorize

> Terraform is a declarative reconciliation engine: configuration states the desired managed infrastructure, providers observe and change remote systems, state records object ownership, and plans show the actions required to make reality match the declaration.

### Mastery check

Explain why each statement is wrong:

1. “Terraform state is our EC2 backup.”
2. “A clean plan proves every AWS resource is managed.”
3. “Terraform runs `network.tf` before `ec2.tf` because of the filenames.”
4. “If `terraform validate` succeeds, the deployment is approved and will work.”

Correct answers:

1. State records Terraform ownership and attributes; EBS/AWS Backup and application backup provide recovery.
2. Terraform refreshes objects already bound to the current state. Separate inventory proves coverage.
3. References create a dependency graph; filenames are only organization.
4. Validation checks language and provider-schema correctness, not permissions, reachability, vendor support, cost, or organizational approval.

---

## 2. HCL: the language you are reading

Terraform configuration uses HashiCorp Configuration Language, or HCL. The two basic shapes are arguments and blocks. See [Terraform configuration syntax](https://developer.hashicorp.com/terraform/language/syntax/configuration).

### Arguments

An argument assigns an expression to a name:

```hcl
region = var.aws_region
```

`region` is the argument name. `var.aws_region` is a reference expression.

### Blocks and labels

```hcl
resource "aws_instance" "lighthouse" {
  instance_type = var.instance_type
}
```

- `resource` is the block type.
- `aws_instance` is the provider resource type.
- `lighthouse` is this repository's local label.
- `instance_type` is an argument.
- `var.instance_type` is an expression.

The full resource address is `aws_instance.lighthouse`.

### Nested blocks

Nested blocks configure a structured part of the parent resource:

```hcl
metadata_options {
  http_tokens = "required"
}
```

This is not a separate AWS resource. It configures EC2 instance metadata behavior inside `aws_instance.lighthouse`.

### Primitive and collection types

| Type | Example | Repository use |
|---|---|---|
| `string` | `"us-east-1"` | Region, AMI, DNS name |
| `number` | `60` | Disk size, retention, CPU threshold |
| `bool` | `true` | Optional feature switches |
| `list(T)` | `["a", "b"]` | Ordered collection |
| `set(T)` | `toset(["a", "b"])` | Unique unordered CIDRs |
| `map(T)` | `{ Owner = "Ops" }` | Tags |
| `object({...})` | structured fields | Provider-returned product codes |
| `null` | `null` | Optional value is absent |

Sets are used for ingress CIDRs because ordering does not matter and duplicates add no value.

### References

Common reference namespaces in this repository:

```hcl
var.aws_region
local.availability_zone
data.aws_caller_identity.current.account_id
aws_vpc.lighthouse.id
each.value
```

References do two jobs: they retrieve a value and often create an implicit dependency.

### String interpolation

```hcl
name = "${var.name}-daily"
```

Terraform evaluates `var.name`, converts it to text, and combines it with `-daily`.

### Conditional expressions

```hcl
count = var.enable_backup ? 1 : 0
```

Read this as: if backups are enabled, create one; otherwise create zero.

### For expressions

The CIDR calculations in [`locals.tf`](../terraform/locals.tf) transform each IPv4 octet into a numeric contribution:

```hcl
[
  for index, octet in split(".", cidrhost(var.vpc_cidr, 0)) :
  tonumber(octet) * pow(256, 3 - index)
]
```

Do not memorize it. Practice reading it from the inside out:

1. normalize the CIDR to its network-base address (host number zero, not the first usable AWS host);
2. split the dotted IPv4 address into octets;
3. iterate with each index and value;
4. convert each octet to a number;
5. calculate its place value;
6. `sum` the resulting list elsewhere.

### Useful functions appearing here

| Function | Meaning |
|---|---|
| `merge` | Combine maps; later keys win |
| `coalesce` | Return the first non-null/non-empty value |
| `try` | Return an expression or fallback if evaluation errors |
| `can` | Return whether an expression can be evaluated |
| `regex` | Match a regular expression |
| `cidrhost` | Calculate a host address inside a CIDR |
| `split` | Divide a string into a list |
| `tonumber` | Convert a value to a number |
| `pow` | Raise a number to a power |
| `sum` | Add a numeric collection |
| `contains` | Test membership |
| `alltrue` / `anytrue` | Reduce Boolean collections |

### Lab 1: read HCL out loud

Open [`security.tf`](../terraform/security.tf). For `aws_vpc_security_group_ingress_rule.admin_https`, say:

> “For every approved HTTPS CIDR, Terraform creates one standalone security-group ingress rule associated with the Lighthouse security group, allowing TCP port 443 from that CIDR.”

Then explain every argument without looking at this guide.

---

## 3. Root modules, files, and directories

The [`terraform/`](../terraform/) directory is the root module. Terraform combines all `.tf` files in that directory into one configuration.

```text
terraform/
  versions.tf     Terraform and provider requirements
  backend.tf      state-storage type
  providers.tf    configured AWS provider and lookups
  variables.tf    input contract
  locals.tf       derived values and cross-input safeguards
  network.tf      VPC, subnet, gateway, routes
  security.tf     KMS and security-group rules
  ec2.tf          AMI, key pair, instance, EIP
  dns.tf          optional DNS
  flow-logs.tf    network metadata logging
  monitoring.tf   EC2 alarms and optional notification
  backup.tf       infrastructure recovery points
  outputs.tf      public module contract
  tests/          Terraform tests
```

Files ending in `.example` are templates. Terraform does not load `terraform.tfvars.example`, `backend.hcl.example`, or `imports.tf.example` automatically.

### Module principle

A module should represent a cohesive ownership and lifecycle boundary. Do not create a module merely to reduce line count. This stack is one root module because its resources form one deployable Lighthouse AWS environment and share one state lifecycle.

If the company later operates several Lighthouse environments, a sensible future design could be:

```text
modules/lighthouse/       reusable child module
environments/prod/        prod root, backend, approved values
environments/recovery/    recovery root, separate state and values
```

Do not refactor to that structure until there is a real second consumer and clear ownership requirements.

### Lab 2: prove files are not execution order

Run:

```bash
terraform graph
```

Find these relationships in the configuration:

```text
aws_instance.lighthouse
  -> aws_subnet.public
  -> aws_security_group.lighthouse
  -> data.aws_ami.lighthouse
  -> local.kms_key_arn
```

The arrows come from references, not filenames.

---

## 4. Initialization, versions, providers, and the lock file

### `terraform init`

Initialization prepares a working directory. Depending on flags and configuration, it:

- initializes the backend;
- downloads provider plugins;
- installs child modules;
- writes working metadata under `.terraform/`;
- creates or honors `.terraform.lock.hcl`.

For safe local study:

```bash
terraform init -backend=false
```

For an approved deployment:

```bash
terraform init -backend-config=backend.hcl
```

### AWS authentication is not a Terraform variable

The AWS provider and the S3 backend obtain credentials through the AWS credential chain. In a company environment, prefer the approved short-lived mechanism—commonly AWS IAM Identity Center/SSO or an assumed role—and verify it before planning:

```bash
aws sts get-caller-identity
```

That response verifies the CLI's current or starting identity; it must match the approved starting account and role for the session. It may not be the final effective identity: the backend can assume the `role_arn` configured in `backend.hcl`, and the provider can use a separate profile or assume-role configuration. Verify each path independently. Review the backend bucket, key, and role before `init`; verify the provider account through this stack's `aws_caller_identity` check and the plan before approval. Success reading state proves neither that the provider targets the correct account nor that apply permission is appropriate.

Never put access keys, secret keys, or session tokens in `.tf`, `terraform.tfvars`, `backend.hcl`, shell history, or Git.

### Version constraints versus selections

[`versions.tf`](../terraform/versions.tf) currently allows:

```hcl
required_version = ">= 1.7.0"
version          = ">= 5.80, < 7.0"
```

The constraint describes acceptable versions. [`.terraform.lock.hcl`](../terraform/.terraform.lock.hcl) records the selected provider version and checksums. Commit the lock file so local machines and CI select the reviewed provider build.

Changing a constraint and changing the locked selection are different review events. Provider upgrades can change schemas, defaults, validation, or replacement behavior. Always run a refreshed plan after an upgrade.

### Provider configuration

This repository hard-blocks the wrong account:

```hcl
allowed_account_ids = [var.target_account_id]
```

It also applies default tags. `merge` lets user-supplied tags extend the defaults; because `var.tags` is second, it can override matching default keys. Decide whether that override behavior is intentional before changing tag governance.

### Data sources versus resources

```hcl
data "aws_caller_identity" "current" {}
```

A data source reads information but does not own the remote object lifecycle.

```hcl
resource "aws_vpc" "lighthouse" { ... }
```

A resource declares lifecycle ownership. Terraform may create, update, replace, or destroy it according to the plan.

### Lab 3: provider inspection

```bash
terraform version
terraform providers
```

Be able to answer:

- Which Terraform version is running?
- Which provider is required?
- Which provider version is locked?
- Which files must not be committed? (`.terraform/`, state, real tfvars, backend credentials, saved plans.)

---

## 5. Variables, tfvars, locals, data, resources, and outputs

These are distinct tools. Choosing the correct one makes code understandable.

### Input variables: the module contract

[`variables.tf`](../terraform/variables.tf) says what callers must or may supply. A variable can define:

- type;
- description;
- default;
- whether it is sensitive;
- validation rules.

No default means the decision must be explicit. This is why account, Region, AMI identity, instance size, storage size, and core CIDRs are required inputs.

### Variable validation: validate one input by itself

```hcl
validation {
  condition     = var.root_volume_size_gib >= 53
  error_message = "root_volume_size_gib must be at least 53 GiB..."
}
```

Variable validation should normally inspect that variable. Use it for type/shape/range constraints.

### Cross-variable preconditions

Some rules involve multiple inputs. [`locals.tf`](../terraform/locals.tf) uses `terraform_data.input_validation` with lifecycle preconditions:

```hcl
condition = (var.dns_zone_id == null) == (var.dns_name == null)
```

This means both DNS values must be present or both absent.

Important distinction: a failed precondition blocks planning/apply. A Terraform `check` assertion reports a warning and continues, so it is not appropriate for a hard safety gate.

### tfvars: values, not reusable logic

[`terraform.tfvars.example`](../terraform/terraform.tfvars.example) shows the shape of environment decisions. The real `terraform.tfvars` is ignored by Git because it can reveal internal infrastructure.

Keep reusable logic in `.tf` files. Keep environment-specific approved values in an appropriate protected delivery mechanism.

### Variable loading and precedence

Terraform can receive the same variable from several places. For practical troubleshooting, remember this order from lower to higher precedence:

1. the variable's `default`;
2. `TF_VAR_name` environment variables;
3. `terraform.tfvars` or `terraform.tfvars.json`;
4. automatically loaded `*.auto.tfvars` or `*.auto.tfvars.json` files, processed lexically;
5. `-var-file=...` and `-var=...` command-line arguments, in command order.

The later, higher-precedence value wins. HCP Terraform/Enterprise has its own workspace variable precedence model, so use its documentation when runs execute there.

To debug an unexpected value, inventory every source rather than editing the first tfvars file you see. Do not print secrets while investigating. Environment variables and CLI arguments can leak through process inspection, shell history, or CI logs; use the company's protected variable/secret mechanism for sensitive values.

### Locals: named derived values

Locals reduce repetition and give meaning to expressions:

```hcl
alarm_actions = var.alarm_email == null ? [] : [aws_sns_topic.lighthouse[0].arn]
```

A local is not user input and is not stored separately. It is an expression evaluated as part of the graph.

### Outputs: the root module's published contract

[`outputs.tf`](../terraform/outputs.tf) exposes values operators or downstream automation need, such as `instance_id`, `elastic_ip`, and `node_vpn_endpoint`.

Do not output values merely because they exist. Every output expands the public contract and appears in state. Mark sensitive outputs as `sensitive = true`, but remember this hides normal CLI display; it does not remove the value from state.

### Lab 4: classify every symbol

For this expression:

```hcl
value = var.dns_name == null ? aws_eip.lighthouse.public_ip : var.dns_name
```

Identify:

- two input references;
- one managed-resource attribute;
- the Boolean comparison;
- the conditional true result;
- the conditional false result.

Then predict the output with and without `dns_name`.

---

## 6. `count`, `for_each`, and stable resource addresses

### `count`

This stack uses `count` for zero-or-one optional resources:

```hcl
count = var.enable_backup ? 1 : 0
```

When enabled, the address becomes indexed:

```text
aws_backup_vault.lighthouse[0]
```

Use `count` when instances are naturally positional or the choice is zero/one.

### `for_each`

Ingress rules use `for_each` over a set of CIDRs:

```hcl
for_each  = var.admin_https_cidrs
cidr_ipv4 = each.value
```

Addresses are keyed by the CIDR string:

```text
aws_vpc_security_group_ingress_rule.admin_https["198.51.100.10/32"]
```

This is more stable than list indexes. Adding a CIDR creates one keyed instance without shifting unrelated addresses.

### The address-stability principle

Terraform tracks resource instances by address. Changing from `count` to `for_each`, renaming a resource, or changing keys can look like destroy/create even if your intent is only refactoring. Use `moved` blocks or an explicit state migration plan.

For a simple rename, preserve ownership declaratively:

```hcl
moved {
  from = aws_instance.lighthouse
  to   = aws_instance.appliance
}
```

The next plan should show an address move rather than remote destruction and recreation. Commit the `moved` block with the rename so every state using the module can migrate. More complex changes—especially changing instance keys—need an explicit, reviewed migration design and backups of state.

### Lab 5: predict instance addresses

If `admin_https_cidrs` is:

```hcl
["198.51.100.10/32", "198.51.100.11/32"]
```

write the two exact Terraform addresses. Then explain what happens if the first CIDR is removed.

---

## 7. The dependency graph and execution order

Terraform derives implicit dependencies from references.

```hcl
resource "aws_subnet" "public" {
  vpc_id = aws_vpc.lighthouse.id
}
```

Because the subnet needs the VPC ID, Terraform knows the VPC must exist first. The major graph is approximately:

```text
variables + provider data
          |
          v
locals + input validation
          |
          v
VPC -> Internet Gateway
 |          |
 v          v
subnet -> route table -> association
 |                            |
 +----------------------------+
              |
              v
KMS + security group + AMI + key pair
              |
              v
       Lighthouse EC2
          /       \
         v         v
       EIP       alarms
        |
        v
       DNS

EC2 -> AWS Backup selection
VPC -> VPC Flow Log -> CloudWatch Logs
```

[`ec2.tf`](../terraform/ec2.tf) also uses:

```hcl
depends_on = [aws_route_table_association.public]
```

This explicit dependency says the route-table association must exist before EC2. Use `depends_on` only when the dependency is real but cannot be inferred from a value reference. Excessive explicit dependencies make plans more conservative and hide design clarity.

### Lab 6: trace one complete path

Trace `var.vpc_cidr` through:

1. variable validation;
2. local subnet-containment calculation;
3. `aws_vpc.lighthouse`;
4. `aws_subnet.public` through the VPC ID;
5. `aws_instance.lighthouse` through the subnet ID;
6. the EIP association;
7. DNS and output values.

If you cannot explain why each arrow exists, follow the exact reference in code.

---

## 8. AWS networking through Terraform

[`network.tf`](../terraform/network.tf) and [`security.tf`](../terraform/security.tf) model different layers. A route says where packets can go; a security-group rule says which flows are permitted.

### Packet path

```text
Remote node or administrator
        |
        v
Public DNS (optional)
        |
        v
Elastic IP
        |
Internet Gateway performs public/private address translation
        |
public route table: 0.0.0.0/0 -> IGW
        |
public subnet
        |
security group evaluates protocol, port, and source
        |
Lighthouse EC2 private network interface
        |
Lighthouse service must actually be listening
```

The subnet is public because its associated route table has a route to an Internet Gateway. `map_public_ip_on_launch = false` means instances do not receive an automatically assigned public IP. Lighthouse gets a separately managed stable Elastic IP instead.

### Security-group flows

| Flow | Rule | Intent |
|---|---|---|
| TCP/443 | `admin_https` | Web UI/API from restricted administrator paths |
| TCP/22 | `admin_ssh` | Optional restricted recovery CLI |
| TCP/8443 | `node_enrollment` | Optional enrollment-only API |
| UDP/1194 | `node_vpn` | Ongoing tunnels from enrolled nodes |
| UDP/8194 | `remote_ip_access` | Optional Remote IP Access |
| all outbound | `all_ipv4` | DNS, NTP, updates, licensing, replies until narrowed |

Security groups are stateful: allowed outbound requests permit related response traffic, and allowed inbound sessions permit their response traffic. They are not a substitute for Lighthouse authentication or authorization.

### CIDR intuition

- `/32` is one IPv4 address.
- `/26` has 64 total addresses.
- `/24` has 256 total addresses.
- `0.0.0.0/0` is every IPv4 address.

The stack prohibits world-open administration. Public node VPN or enrollment access requires an explicit acknowledgement variable because cellular carrier source addresses may be unpredictable. That acknowledgement does not make exposure safe by itself; it records that a specific exception must be reviewed.

### Lab 7: diagnose a timeout

Scenario: DNS resolves correctly, but an approved administrator cannot load HTTPS.

Check in this order:

1. Does DNS resolve to the current EIP?
2. Is the EIP associated with the expected instance?
3. Is the subnet associated with the public route table?
4. Does the route point to the attached Internet Gateway?
5. Does `admin_https_cidrs` contain the actual public source address?
6. Does the security group allow TCP/443?
7. Are network ACLs or upstream controls blocking the flow?
8. Is Lighthouse running and listening on 443?
9. Is the TLS/application layer returning an error rather than timing out?

The expert move is locating the failing layer, not changing several layers at once.

---

## 9. EC2, AMI provenance, storage, and lifecycle

[`ec2.tf`](../terraform/ec2.tf) turns a vendor AMI into the running appliance.

### AMI path

```text
approved AMI ID
  + approved owner account
  + approved Marketplace product code
            |
            v
data.aws_ami.lighthouse lookup
            |
      postconditions verify identity
            |
            v
aws_instance.lighthouse.ami
```

Pinning an exact AMI makes releases deliberate. The owner and product-code postconditions reduce the risk of launching a wrong image that happens to have a valid-looking ID.

### EC2 controls worth understanding

- `associate_public_ip_address = false`: use the explicit EIP.
- `monitoring = true`: enable detailed EC2 metrics.
- `http_tokens = "required"`: require IMDSv2 session tokens.
- encrypted `gp3`: protect the root disk with KMS.
- `key_name`: inject the approved public key for the vendor-supported account.
- `prevent_destroy = true`: block Terraform-planned destruction.
- `create_before_destroy = true`: ask Terraform to create the replacement security group before removing the old one.

`prevent_destroy` is not magical protection. It does not stop deletion through the AWS console/API, another state, or an administrator editing the code to remove the lifecycle rule. IAM, approvals, audit, and operational procedures remain necessary.

[`security.tf`](../terraform/security.tf) uses `create_before_destroy` to reduce interruption during security-group replacement. It is an ordering instruction, not a guarantee: replacement can still fail if AWS uniqueness constraints, quotas, dependencies, or naming rules prevent old and new objects from coexisting. Read the plan and provider behavior before adding lifecycle rules. Do not use `ignore_changes` merely to make drift disappear; it deliberately gives up management of the named attributes and must have a documented owner and reason.

### Replacement thinking

Provider schemas decide which arguments can update in place and which force replacement. Do not guess. Inspect the plan.

| Proposed change | Typical risk to investigate |
|---|---|
| Tags | Usually in-place |
| CPU alarm threshold | In-place alarm update |
| Security-group source | One keyed rule removed/created |
| Root-volume increase | Often in-place, but verify AMI/provider constraints |
| Instance type | May stop/start or replace depending on context; inspect plan |
| AMI | Replacement of the instance is expected |
| Subnet/AZ | Replacement is expected |
| KMS key | Can force replacement or make recovery data inaccessible |

### Lab 8: plan-risk review on paper

For each row above, write:

- the Terraform address affected;
- likely blast radius;
- evidence needed before approval;
- rollback or forward-recovery approach;
- post-change test.

---

## 10. IAM, KMS, logs, monitoring, and backup

### Trust versus permission

An IAM trust policy answers **who may assume a role**. A permissions policy answers **what the assumed role may do**.

In [`flow-logs.tf`](../terraform/flow-logs.tf):

- the trust policy allows the VPC Flow Logs service principal to assume the role;
- the permissions policy allows log stream creation and event writes;
- the role and policy are attached;
- the VPC Flow Log uses that role and the CloudWatch log group.

Trace every reference before changing IAM. Broadening a wildcard can expand far beyond the visible feature.

### KMS

The stack either reuses an approved KMS key or creates one. The key encrypts EBS and the AWS Backup vault. Rotation is enabled and Terraform destruction is guarded.

Encryption answers “can unauthorized readers understand stored bytes?” It does not answer whether backups are complete, restorable, application-consistent, or retained for the right period.

### Three different observability layers

| Layer | This repository provides | What it does not prove |
|---|---|---|
| Network | VPC Flow Logs | Lighthouse application behavior or payload content |
| Infrastructure | EC2 status and CPU alarms | Login, disk capacity, VPN health, node health |
| Application | Configured later in Lighthouse | Not created by this Terraform stack |

### Two different backup layers

| Backup | Covers | Limitation |
|---|---|---|
| AWS Backup/EBS recovery point | EC2/EBS infrastructure | Not automatically application-consistent |
| Lighthouse vendor backup | Application configuration/data | Must be designed, exported, protected, and restore-tested separately |

### Lab 9: trace optional flow logs

Starting at `var.enable_vpc_flow_logs`, list every conditional address and dependency needed to create `aws_flow_log.lighthouse`. Then repeat with the variable set to `false` and explain why references using `[0]` remain safe inside other zero-count blocks.

---

## 11. Backend, state, locking, and secrets

[`backend.tf`](../terraform/backend.tf) declares the S3 backend type. [`backend.hcl.example`](../terraform/backend.hcl.example) demonstrates backend settings supplied at initialization.

Backend configuration is separate because backends initialize before normal variable evaluation. A backend block cannot refer to `var.*` or `local.*`. See [backend configuration](https://developer.hashicorp.com/terraform/language/backend).

### What state contains

- resource addresses;
- remote object identities;
- provider association;
- resource attributes and dependency metadata;
- outputs;
- potentially sensitive values.

Secure remote state needs encryption, access control, audit, recovery/versioning, and locking where supported. HashiCorp recommends remote state for teams and warns against storing state in ordinary version control. See [state storage and locking](https://developer.hashicorp.com/terraform/language/state/backends).

### Commands you must understand before using them

```bash
terraform state list
terraform state show ADDRESS
terraform show
terraform show -json
terraform plan -refresh-only
terraform state pull
```

- `state list` shows addresses bound in the selected state.
- `state show` prints one bound object's attributes.
- `show` renders state or a saved plan.
- `show -json` is machine-readable and may expose sensitive values.
- `plan -refresh-only` proposes updating state to reflect remote changes, not enforcing configuration.
- `state pull` prints the complete sensitive state. Treat it like a secret.

Avoid direct state editing and casual `state push`. State manipulation can sever ownership mappings even when AWS itself is unchanged.

### State boundaries and CLI workspaces

A state boundary is an ownership and blast-radius decision. Separate states can reduce the scope of a failure, but they also introduce coordination, cross-state dependencies, access policies, and more operational work. Split by lifecycle, ownership, security boundary, and deployment independence—not simply because a directory has many files.

Terraform CLI workspaces store multiple state instances behind one configuration/backend. This repository does not use them. Do not assume workspaces provide strong account, credential, or access isolation; production and recovery environments often deserve explicit root modules, backend keys, roles, and approval paths instead.

### The one-owner rule

One remote object must have one authoritative resource address in one authoritative state. Two states managing the same object can fight, overwrite, or destroy it based on conflicting declarations.

### Safe local state lab

Create a temporary directory outside this repository and use only the built-in `terraform_data` resource:

```hcl
terraform {
  required_version = ">= 1.7.0"
}

variable "message" {
  type    = string
  default = "hello"
}

resource "terraform_data" "lesson" {
  input = var.message
}

output "message" {
  value = terraform_data.lesson.output
}
```

In that disposable directory only:

```bash
terraform init
terraform plan
terraform apply
terraform state list
terraform state show terraform_data.lesson
terraform plan -var='message=goodbye'
terraform destroy
```

This lab teaches local state without AWS credentials. Never copy that local-state pattern into the production stack.

---

## 12. Reading plans like an owner

Plan symbols commonly mean:

| Symbol | Meaning |
|---|---|
| `+` | create |
| `~` | update in place |
| `-` | destroy |
| `-/+` | destroy then create replacement |
| `+/-` | create replacement then destroy old object |
| `<=` | read a data source |
| `(known after apply)` | provider/AWS determines value later |

Never approve by looking only at the final count. Read the attributes that cause each change.

### Lighthouse plan-review order

1. Confirm backend, account, and Region.
2. Confirm AMI ID, owner, and product code.
3. Look for any instance, EIP, subnet, route, DNS, or KMS replacement/destruction.
4. Review every ingress source, protocol, and port.
5. Review IAM trust and permissions changes.
6. Confirm encryption, backup, log retention, and alarms remain present.
7. Confirm tags and ownership metadata.
8. Compare the plan to the approved decision/change record.
9. State the blast radius in plain English.
10. Apply only the reviewed saved plan.

### Saved plan flow

```bash
terraform plan -out=tfplan
terraform show tfplan
terraform apply tfplan
```

Saved plans contain infrastructure and backend details and may contain secrets. Do not commit or publish them.

### Explain a plan to an approver

Use this structure:

```text
Intent: what outcome is requested?
Scope: which Terraform addresses and AWS objects change?
Actions: how many create/update/replace/destroy operations?
Risk: what can interrupt access or recovery?
Controls: what tests, approvals, and protections exist?
Recovery: how do we restore service if the result is bad?
Verification: what proves success after apply?
```

---

## 13. Testing and test-driven Terraform

[`tests/lighthouse.tftest.hcl`](../terraform/tests/lighthouse.tftest.hcl) uses Terraform's native test framework. Provider mocking arrived in Terraform 1.7. See [Terraform tests](https://developer.hashicorp.com/terraform/language/tests) and [provider mocking](https://developer.hashicorp.com/terraform/language/tests/mocking).

### Structure

```hcl
mock_provider "aws" { ... }

variables { ... }

run "baseline_configuration_plans" {
  command = plan

  assert {
    condition     = aws_instance.lighthouse.root_block_device[0].encrypted
    error_message = "The Lighthouse root volume must be encrypted."
  }
}
```

- `mock_provider` uses the real provider schema but fake computed values.
- `mock_data` supplies deterministic data-source values.
- the root `variables` block provides baseline inputs.
- each `run` is a scenario.
- `command = plan` avoids real creation.
- `assert` proves a positive invariant.
- `expect_failures` proves invalid input is rejected.

### What these tests prove

- expressions and schemas can plan;
- safety validations fail where expected;
- important resource arguments remain configured;
- enabled/disabled branches produce expected resources.

### What they do not prove

- real AWS permissions;
- Marketplace entitlement;
- AMI availability in the chosen Region;
- quotas and organizational controls;
- network reachability;
- Lighthouse boot/application health;
- vendor sizing, licensing, or recovery behavior.

### Lab 10: TDD an IPv6 rejection test

1. Add a test run using `admin_https_cidrs = ["2001:db8::/128"]`.
2. Set `expect_failures = [var.admin_https_cidrs]`.
3. Run `terraform test` and prove the existing validation catches it.
4. Revert the lab unless the team wants to keep the regression test.

For a new behavior, follow RED → GREEN → IMPROVE:

1. write the failing test;
2. observe the intended failure;
3. implement the smallest change;
4. run all tests;
5. refactor names/messages;
6. run format, validation, and tests again.

---

## 14. Import, drift, and brownfield adoption

An existing AWS object is not managed merely because matching Terraform code exists.

### Three different actions

| Action | Meaning |
|---|---|
| Discovery | Read what exists; no Terraform ownership |
| Import | Bind an existing object ID to a Terraform resource address |
| Management | Future plans may update or destroy the bound object |

[`imports.tf.example`](../terraform/imports.tf.example) provides starting blocks for a manually built instance, EIP, and security group. Import is safe only after:

1. proving no other state or CloudFormation stack owns the object;
2. making configuration describe the live object accurately;
3. reviewing a plan for imports with no unexpected changes/replacements/destroys;
4. importing each object once;
5. confirming a clean post-import plan.

### Drift

Drift is a difference among configuration, state, and the remote object. A console change is not automatically bad; it may be an approved incident action. The right response is:

1. identify who changed what and why;
2. decide whether the change is approved intent;
3. update code to retain it or plan to restore the code-defined value;
4. review and apply deliberately;
5. restore a clean plan.

Do not auto-apply drift on privileged network infrastructure.

---

## 15. CI/CD and repository workflow

The [GitHub workflow](../.github/workflows/terraform-checks.yml) runs:

```text
checkout pinned commit
  -> install Terraform 1.7.5
  -> fmt check
  -> init without production backend
  -> validate
  -> mocked tests
```

The actions are pinned to full commit SHAs to reduce supply-chain risk. The workflow has read-only repository permissions.

It intentionally does not:

- initialize production state;
- authenticate to AWS;
- generate a real AWS plan;
- apply infrastructure;
- configure or test Lighthouse.

The [Makefile](../Makefile) offers the same local entry points. CI is a quality gate, not a deployment approval system.

---

## 16. The safe change method

Use this every time:

```text
1. Read DECISIONS.md and the change request.
2. Identify the approved outcome and owner.
3. Trace current code, state addresses, and dependencies.
4. Predict plan impact and blast radius.
5. Write/update the test first.
6. Make the smallest cohesive code change.
7. Run terraform fmt.
8. Run terraform validate.
9. Run terraform test.
10. Review the entire Git diff.
11. Obtain a real plan under approved credentials/backend.
12. Review every create/update/replace/destroy.
13. Apply the exact approved saved plan.
14. Perform infrastructure and application checks.
15. Require a clean follow-up plan.
16. Record decision and operational evidence.
```

### Progressive contribution labs

Complete these on a branch. Do not apply to AWS.

#### Beginner: harmless output

Add an output for the selected Availability Zone. Add a test assertion. Run all checks. Explain why adding an output changes state but not AWS infrastructure.

#### Beginner: retention validation

Write a failing test requiring backup retention to be at least the approved minimum. Add variable validation. Explain whether changing retention updates or replaces the backup plan.

#### Intermediate: optional alarm

Design an optional EC2 alarm using a new variable, resource, local action list, and positive/negative tests. Explain why EC2 metrics are not Lighthouse application health.

#### Intermediate: new ingress flow

Model an approved feature flow using a feature flag and `for_each`. Add hard source validation and public-exposure acknowledgement if applicable. Predict the instance addresses.

#### Advanced: refactor without plan change

Move a repeated expression into a local. Prove formatting, validation, tests, and the real plan are unchanged.

#### Expert: module design on paper

Propose a reusable child module for a real second Lighthouse environment. Document inputs, outputs, state boundaries, provider ownership, and every resource address migration. Do not refactor before proving how existing state moves safely.

---

## 17. Debugging by lifecycle stage

Random edits are not debugging. First locate the stage.

### Formatting or parsing

```bash
terraform fmt -check -recursive
terraform validate
```

Look for malformed HCL, wrong block nesting, missing arguments, or type errors.

### Initialization

Look at Terraform version, provider constraints, the lock file, network access, backend settings, and credentials. Run `terraform providers` to understand requirements.

### Input validation/precondition

Read the exact error message and address. Do not weaken the guardrail just to make a plan succeed; correct the input or obtain the required design approval.

### Provider/data lookup

For this stack, check account, Region, Marketplace subscription, AMI ID, approved owner/product code, permissions, and availability zones.

### Unexpected replacement

Stop. Identify the exact forcing attribute. Determine service interruption, EIP behavior, disk/data handling, recovery sequence, and vendor implications.

### Partial apply

Do not blindly rerun. Record the error, inspect the remote objects and state, then generate a fresh plan. Terraform may have completed some actions before failing.

### Connectivity

Trace DNS → EIP → Internet Gateway/route → security group → instance → Lighthouse service → node VPN. Change one layer only when evidence identifies it.

### State lock

Determine whether another run is active. Never force-unlock a legitimate active operation. Confirm the lock owner/run is dead and follow the backend recovery procedure.

---

## 18. Mistakes experienced engineers refuse to make

- Applying without reading the complete plan.
- Using `-target` as a normal deployment workflow.
- Using `-refresh=false` during high-risk review without understanding ignored drift.
- Editing state JSON directly.
- Force-unlocking without proving the owning run is dead.
- Importing an object already owned by another state.
- Committing state, plans, real tfvars, backend credentials, or keys.
- Treating `sensitive = true` as encryption or removal from state.
- Using `0.0.0.0/0` for administration.
- Assuming a successful EC2 status check means Lighthouse works.
- Assuming AWS Backup is an application-consistent Lighthouse backup.
- Renaming/count-to-for_each refactoring without an address migration.
- Adding `depends_on` everywhere instead of modeling real references.
- Approving replacement because “Terraform says so.”
- Letting an out-of-band recovery system depend entirely on the network it must recover.

---

## 19. The explain-it-out-loud exam

Answer without notes:

1. What does Terraform own in this repository?
2. What does it deliberately not configure?
3. What is the difference between configuration, state, live AWS, plan, and apply?
4. Why are filenames not execution order?
5. What is a provider, and what belongs in its configuration?
6. What is the difference between a data source and a resource?
7. Why does the AMI use a data source while EC2 uses a resource?
8. How do `count` and `for_each` change resource addresses?
9. How is the wrong account blocked?
10. How is AMI provenance verified?
11. Why are some rules variable validations and others preconditions/postconditions?
12. What makes the subnet public?
13. Why can a route exist while the connection is still blocked?
14. Why use an EIP rather than an automatic public IP?
15. What exactly does `prevent_destroy` protect?
16. What do mocked tests prove and not prove?
17. What information can state and saved plans expose?
18. How do you safely adopt a manually created instance?
19. What is drift, and how do you reconcile it?
20. Why is AWS Backup not sufficient alone?
21. What must happen after apply before production acceptance?
22. When should you refuse to apply?

If an answer uses a buzzword, define the buzzword and connect it to an exact file/address.

---

## 20. Capstone: prove you own the system

Produce all of these:

1. A ten-minute whiteboard explanation of the complete dependency graph.
2. A table mapping every `.tf` file to inputs, resources, outputs, and operational owner.
3. A safe pull request containing one approved change and its tests.
4. A written plan review listing creates, updates, replacements, and destroys.
5. A rollback or forward-recovery description.
6. A post-change infrastructure and application validation checklist.
7. A clear explanation of AWS infrastructure ownership versus Lighthouse application ownership.

### Mastery rubric

| Level | Evidence |
|---|---|
| Reader | Can identify all block/reference types and navigate the files |
| Operator | Can prepare inputs, read plans, and follow stop conditions |
| Contributor | Can implement tested changes and predict dependencies |
| Reviewer | Can find exposure, replacement, ownership, state, and test risks |
| Owner | Can design, operate, recover, teach, and refuse unsafe changes |

You are at “owner” level when you can explain why the current design exists, change it under evidence and approval, predict what Terraform will do, recover when reality differs, and teach another engineer the same mental model.

---

## Command cheat sheet

### Safe local quality loop

```bash
export TF_DATA_DIR="$(mktemp -d)"
terraform -chdir=terraform fmt -recursive
terraform -chdir=terraform init -backend=false
terraform -chdir=terraform validate
terraform -chdir=terraform test
unset TF_DATA_DIR
```

Run this from the repository root in a fresh clone/worktree. The temporary Terraform data directory prevents reuse of production backend metadata; your operating system can clean up the temporary directory later.

### Approved environment workflow

```bash
cd terraform
terraform init -backend-config=backend.hcl
terraform fmt -check -recursive
terraform validate
terraform test
terraform plan -out=tfplan
terraform show tfplan
terraform apply tfplan
terraform plan
```

### Inspection commands

```bash
terraform version
terraform providers
terraform graph
terraform output
terraform state list
terraform state show ADDRESS
terraform show -json tfplan
terraform console
```

Do not paste JSON plan output into tickets, chat, public logs, or unprotected CI artifacts. `terraform show -json tfplan` can reveal values that human-readable output redacts as sensitive.

Do not run state-changing commands just because they appear in a cheat sheet. Understand the selected backend, credentials, state, and blast radius first.

---

## Change-design template

Copy this into a pull request or change record:

```text
Desired outcome:
Approval/decision evidence:
Current Terraform addresses:
Proposed code change:
Expected plan actions:
Possible replacements/destroys:
Security/network impact:
State/import/migration impact:
Tests added or changed:
Rollback or forward-recovery plan:
Post-apply infrastructure checks:
Post-apply Lighthouse checks:
Documentation/owner updates:
```

## Plan-review template

```text
Backend/state key verified:
AWS account verified:
Region verified:
Commit and lock file verified:
AMI ID/owner/product verified:
Creates:
Updates:
Replacements:
Destroys:
Ingress/egress changes:
IAM/KMS changes:
Route/EIP/DNS changes:
Backup/logging/monitoring changes:
Sensitive data handling:
Approved intent matches plan:
Recovery plan accepted:
Post-change owner/tester:
Decision: approve / reject / revise
```

## Official documentation index

- [Terraform language](https://developer.hashicorp.com/terraform/language)
- [HCL configuration syntax](https://developer.hashicorp.com/terraform/language/syntax/configuration)
- [Terraform state](https://developer.hashicorp.com/terraform/language/state)
- [Purpose of state](https://developer.hashicorp.com/terraform/language/state/purpose)
- [Backends](https://developer.hashicorp.com/terraform/language/backend)
- [State storage and locking](https://developer.hashicorp.com/terraform/language/state/backends)
- [`terraform plan`](https://developer.hashicorp.com/terraform/cli/commands/plan)
- [`terraform apply`](https://developer.hashicorp.com/terraform/cli/commands/apply)
- [Terraform tests](https://developer.hashicorp.com/terraform/language/tests)
- [Provider mocking](https://developer.hashicorp.com/terraform/language/tests/mocking)
- [Sensitive data](https://developer.hashicorp.com/terraform/language/manage-sensitive-data)
- [AWS provider documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

Use documentation matching the repository's Terraform and provider versions when behavior differs across releases.
