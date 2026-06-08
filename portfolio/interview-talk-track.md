# Interview Talk Track — Azure Landing Zone Reference Architecture

**Use case:** VP Cloud Architect or Solutions Architect interview  
**Duration:** 3–5 minutes (expandable with follow-up questions)  
**Tone:** Conversational, business-value-forward

---

## Opening — The Business Problem

> "The scenario I designed this against is an enterprise with roughly 1,900 on-premises servers — healthcare manufacturing, ERP-heavy, regulated — that needs to move to Azure without losing control of the environment in the process.
>
> The business problem isn't 'how do we lift and shift servers.' It's 'how do we adopt cloud at a pace the business demands without creating 30 ungoverned subscriptions that become audit findings six months later.' I've seen that movie. The migration finishes, leadership asks for a compliance report, and the cloud team spends the next quarter retrofitting governance onto workloads that should have inherited it on day one.
>
> A Landing Zone solves that by making compliance the default state — not a post-migration project."

---

## Architecture Decisions — What and Why

> "I structured the management group hierarchy around five tiers: a root for org-wide guardrails, a platform layer for shared services — connectivity, identity, management — landing zones split into Corp and Online for different security postures, a Sandbox for experimentation that doesn't inherit production restrictions, and a Decommissioned group for retired subscriptions that shouldn't be able to create new resources.
>
> The reason for that split isn't textbook architecture — it's operational. Corp landing zones host ERP systems like Sage 100 and warehouse management. Those workloads don't need public internet access. Online landing zones do. If you put them in the same policy inheritance chain, you either over-restrict your external apps or under-protect your internal ones.
>
> For networking, I chose hub-spoke over Virtual WAN. At this scale — two primary regions, four on-prem sites, predictable traffic patterns — hub-spoke gives the platform team explicit control over routing and firewall inspection. Virtual WAN is the right answer at global multi-region scale, and I documented the trigger criteria for when to migrate. But starting with VWAN for a lift-and-shift migration adds operational complexity the team doesn't need on day one.
>
> Governance is policy-driven, not runbook-driven. Azure Policy denies non-compliant resources at creation. At 50 servers a week during migration waves, you cannot rely on humans following a checklist every time. Policy is the control. Exemptions are the exception — documented, time-bound, approved by the cloud center of excellence.
>
> Identity is Entra ID as the primary plane. Hybrid sync supports legacy ERP during transition, but every new cloud-native workload authenticates through Entra ID — PIM for elevation, Conditional Access for human access, managed identities for service-to-service. Standing Owner assignments are not part of this design."

---

## Operations Background — Why It Matters

> "What shapes this architecture differently from a pure infrastructure design is my background. I spent over ten years in enterprise operations — healthcare manufacturing, ERP implementations, warehouse management systems. I led a full Scanco and Sage 100 WMS implementation in 2024. I know what happens on the manufacturing floor when the network goes down for an unplanned change.
>
> That operational reality drives three things in this design:
>
> First, platform deploys before workloads. Not because I like sequencing diagrams — because I've seen what happens when application teams get subscriptions before the hub VNet exists. They build workarounds. Those workarounds become production dependencies.
>
> Second, the Decommissioned management group. Migration isn't just provisioning — it's retirement. When you move 1,900 servers, you're also turning off 1,900 servers. Without a governed decommission path, zombie subscriptions accumulate cost and access sprawl.
>
> Third, the Sandbox is isolated from production policy inheritance. Developers need room to experiment, but experimentation shouldn't require a policy exemption request. Sandbox gets budget caps and SKU restrictions instead of full Corp deny policies.
>
> I design for the team that operates this at 2 AM, not the team that presents it in a steering committee."

---

## Scaling to 1,900 Servers — Closing

> "The scaling model is structural, not architectural. The same hierarchy that supports a 50-server pilot supports 1,900 servers. The pilot deploys the management groups, the platform subscriptions, and one Corp landing zone with a non-production ERP instance. You validate policy inheritance, hub-spoke connectivity, and RBAC. Then you turn on the migration factory.
>
> Corp landing zones absorb the bulk — roughly 1,400 servers across ERP, manufacturing, and internal systems. Online takes the external-facing workloads. Each wave gets a pre-governed subscription from a Bicep template — peering, policy, RBAC, monitoring are inherited, not configured. The platform team's job during migration waves is exception handling and capacity planning, not per-subscription setup.
>
> At full scale — 30-plus subscriptions, 1,900 servers — the management group hierarchy means a new subscription is compliant the moment it's placed in the tree. That's the difference between cloud adoption and cloud governance. And that's what I'd bring to a VP Cloud Architect role: architecture that scales operationally, not just on paper."

---

## Follow-Up Questions — Prepared Responses

### "How would you handle policy exceptions during migration?"

> "Formal exemption process. Application owner submits justification, cloud architect reviews, exemption is granted with a 90-day expiry and audit tag. Exemptions are tracked in a registry reviewed monthly. The goal is not zero exemptions — legacy ERP sometimes requires a public IP during transition. The goal is zero *undocumented* exemptions."

### "Why Bicep over Terraform?"

> "Azure-only estate, tenant-scope deployment for management groups, no multi-cloud requirement. Bicep eliminates state file management and provides same-day support for new Azure resource types. If the organization had existing Terraform expertise or multi-cloud requirements, I'd reassess. For this scenario, Bicep is lower operational overhead for the platform team."

### "What would make you switch to Virtual WAN?"

> "Five or more regions with any-to-any connectivity requirements, 20 or more branch sites needing meshed connectivity, or a business mandate for fully managed routing without UDR maintenance. I documented those trigger criteria in the ADR so the decision is data-driven, not political."

### "How does this align with CAF and WAF?"

> "CAF Govern maps directly — policy and compliance, resource organization, identity baseline, network topology, security baseline. WAF Reliability comes from hub-spoke redundancy, diagnostic settings to central monitoring, and backup policies. WAF Security comes from deny policies, PIM, Conditional Access, and Defender for Cloud integration. This isn't CAF cosplay — each design area has a specific implementation in the Bicep templates and policy assignments."

### "What's the biggest risk in this design?"

> "Executive pressure to skip platform sequencing and deploy workloads early. That's the failure mode I've seen kill governance programs. Mitigation is deploying Sandbox early so application teams have a governed place to work, and framing the 4–6 week platform phase as risk reduction with a clear gate criteria checklist."

---

## Delivery Tips

- Lead with the business problem, not the technology stack.
- Use the 1,900-server number early — it signals enterprise scale thinking.
- Reference the ERP/WMS background naturally when discussing operational design choices.
- If the interviewer is technical, offer to walk through the Bicep management group template or the policy inheritance diagram.
- If the interviewer is executive, stay on governance-at-scale and migration factory economics.
- Close with the "compliant the moment it's placed in the tree" line — it's the memorable takeaway.
