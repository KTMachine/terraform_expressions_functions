# 4e: Expressions and Functions

Predict-then-check drills in `terraform console`, then a provider-free config using locals, for expressions, cidrsubnet, lookup and merge.

## Run it
    cd "4e-functions"
    terraform console < drills/part-1.txt

## Drills
- [Part 1: strings and numbers](drills/part-1.txt) ✅
- [Part 2: collections](drills/part-2.txt) ✅
- [Part 3: cidrsubnet / cidrhost](drills/part-3.txt) ✅
- [Part 4: conditionals, for, splat, templates](drills/part-4.txt) ✅
- [Part 5: config (variables, locals, terraform_data, outputs)](drills/part-5.txt) ✅
- [Part 6: templatefile](templates/user_data.sh.tftpl) ✅
- [Part 7: dynamic blocks](dynamics/) ✅
- [Part 8: challenge](challenge/) ✅

## Part 5: one config, three environments

Files: `00-variables.tf`, `01-locals.tf`, `02-main.tf`, `03-outputs.tf`. No cloud provider: `terraform_data` is built in, so `init` downloads nothing and apply only writes local state.

| Run | AZs | Instance type | Plan |
|---|---|---|---|
| `terraform apply` (dev) | 1a, 1b | t3.micro | 2 to add |
| `-var env=prod` | 1a, 1b, 1c | t3.large | 1 add, 2 change |
| `-var env=qa` | – | – | **Fails validation** before any plan |
| `-var env=stage` | 1a, 1b | t3.small (lookup default) | 2 change, 1 destroy |
| back to dev, then `destroy` | – | – | 2 destroyed |

What each step showed:
- **Conditional:** `env == "prod" ? 3 : 2` sets how many AZs. `slice()` trims the list to that count.
- **for + cidrsubnet:** public subnets are `10.0.0.x/24`, private start at `10.0.10.0/24` (`i + 10`).
- **lookup default:** `stage` isn't in the map, so it falls back to `t3.small`.
- **merge:** common tags plus `extra_tags`; changing `env` updates tags in place.
- **for_each on a map:** going prod → stage destroyed `us-east-1c` "because key is not in for_each map". Removing a key removes that instance.
- **terraform_data:** a change to `input` is an update in place, not a replace.
- **validation:** `contains(["dev","stage","prod"], var.env)` stops `qa` at the variable, before planning.
- **terraform fmt** rewrote 3 of my files. Run it before every commit.
- `terraform plan -destroy` previews a destroy without doing it.

## Part 6: templatefile and directives
`templates/user_data.sh.tftpl` is rendered by `templatefile("${path.module}/templates/...", { name, ports, env })`.
- `%{ for p in ports ~}` loops over the list; `~` strips the newline so there are no blank lines.
- `%{ if env == "prod" ~}` adds a line only in prod, so dev output has no hardening line.
- `terraform output -raw user_data` prints the script as plain text (no quotes or EOT markers).
- Real use: `user_data = base64encode(templatefile(...))` in an EC2 launch template.

## Part 7: dynamic blocks (plan only, nothing created)
`dynamics/main.tf` builds one security group whose `ingress` blocks come from `var.rules` (a list of objects).
- `terraform init` installed hashicorp/aws v6.75.0 and created `.terraform.lock.hcl` (committed; `.terraform/` is ignored).
- **Plan 1:** `for_each = var.rules` → 3 ingress rules (22 from 203.0.113.0/24, 80 and 443 from anywhere).
- **iterator:** `iterator = rule` renames `ingress.value` to `rule.value`. The plan doesn't change.
- **Filter:** `for_each = [for r in var.rules : r if r.port != 22]` → 2 rules; SSH is gone.
- Inside `content`, use `<label>.value` (or the iterator name), never `each.value`.
- The plan lists rules as 80, 443, 22, not the order I wrote them. `ingress` is a set, so order doesn't matter.
- Only `plan` was run: no apply, no cost. AWS credentials were still needed to configure the provider.

## Part 8: challenge (written without the solution)
- **merge + for:** `all_subnets` merges two for-expression maps with prefixed keys (`pub-us-east-1a`, `priv-us-east-1a`) → 6 `terraform_data` instances from one `for_each`.
- **sort(distinct(values(...))):** every CIDR, unique and sorted. Gotcha: `sort()` is lexical, so `10.0.10.0/24` lands before `10.0.2.0/24`.
- **length + interpolation:** `"${length(var.ingress_ports)} ports open"` → `"3 ports open"`.
- Workflow: init → fmt (fixed 02-locals.tf) → validate → plan (6 to add) → apply → destroy.

## What I got wrong (and the fix)
- `format("%s-%03d", web, 7)` → *Invalid reference*: bare `web` is read as a resource. Strings need quotes.
- `%3d` vs `%03d`: without the `0` it pads with spaces (`"web-  7"`); with it, zeros (`"web-007"`).
- `max([3, 9, 2]..)` → error. Expanding a list into arguments takes three dots: `max([3, 9, 2]...)`.
- `element(["a", "b", "c"][4])` → *Not enough function arguments*. element takes two arguments: `element(list, index)`.
- `["a", "b", "c"]{4}` → *Extra characters*. Indexing uses square brackets: `[4]`. Curly braces are for maps/objects.
- `cidrsubnet(20.0.0.0/16", ...)` → *Invalid number literal*. Missing the opening quote, so the CIDR was read as a number. CIDRs are strings.
- `cidrsubnet("10.0.1.0/24", 5)` → *Not enough function arguments*. cidrsubnet needs 3 (prefix, newbits, netnum). Picking one IP inside a subnet is `cidrhost(prefix, hostnum)`, which takes 2.
-  `"prod" = "prod" ? 3 : 1` → *Extra characters*. `=` assigns; comparing takes `==`.
- Typed a `variable { }` block into `terraform console` → *Extra characters*. The console evaluates expressions only; blocks go in .tf files.