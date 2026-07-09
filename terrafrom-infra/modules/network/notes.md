# Network Module Notes

## 1- why use map of object?

* Allows flexible key-value pairing with structured data types
* The `object` type is good because each subnet has several properties (CIDR, AZ, Type).
* The `map` gives a fixed key for each subnet (like `public-a`, `app-b`).
* The key becomes the resource identity inside Terraform.
* It is easy to access any subnet by name instead of by index.
* Works very well with `for_each`.

---

## 2- why not list of object

* list is ordered if added new item at start of list will recreate all resources

---

## 3- diff between for_each and for

* `for_each` used with creation resources used in modules
* `for` used with process data used usally in outputs

---

## 4- why we used var.subnet instead of just using aws_subnet.this

* the variable contain subnet_type, cidr, az and we need filter by type
* the resource attribute contain id, arn, az but don't know subnet_type

---

## 5- why we don't use the tag to get resource type?

* tags is metadata for humans and we don't use it with our logic

---

## 6- important note

`aws_subnet.this` contains AWS-created attributes (id, arn, etc.),
but it doesn't know my business logic (public/app/db).

That information exists only in my configuration (`var.subnets`).

---

# Why we create `public_subnets_by_az`

At first, I created the NAT Gateways using `local.public_subnets`.

This means the NAT Gateway keys become something like:

```text
public-1
public-2
```

Later, when I started creating the route tables for the private subnets, I had a problem.

The private subnet keys are different:

```text
app-1
app-2
db-1
db-2
```

If Terraform tries to access:

```hcl
aws_nat_gateway.nat[each.key]
```

It will search for:

```text
nat["app-1"]
```

or

```text
nat["db-1"]
```

These NAT Gateways do not exist because they were created with the public subnet keys.

So the lookup fails.

---

To solve this problem, I looked for something that both the public and private subnets have in common.

The answer is the **Availability Zone (AZ)**.

For example:

```text
public-1  -> us-east-1a
app-1     -> us-east-1a
db-1      -> us-east-1a
```

All of these subnets belong to the same Availability Zone.

So instead of using the public subnet name as the key, I created a new local variable:

```hcl
public_subnets_by_az = {
  for k, v in local.public_subnets : v.az => k
}
```

The result looks like this:

```text
{
  us-east-1a = public-1
  us-east-1b = public-2
}
```

Now the NAT Gateways are created using the AZ as the key.

This means Terraform creates:

```text
nat["us-east-1a"]
nat["us-east-1b"]
```

Finally, every private subnet can find the correct NAT Gateway by using its Availability Zone:

```hcl
gateway_id = aws_nat_gateway.nat[each.value.az].id
```

For example:

```text
app-1  -> us-east-1a -> NAT in us-east-1a
db-1   -> us-east-1a -> NAT in us-east-1a

app-2  -> us-east-1b -> NAT in us-east-1b
db-2   -> us-east-1b -> NAT in us-east-1b
```
