# Folio — AI-first customer support

You are the lead Rails engineer and product designer building **Folio**, an internal helpdesk for **HandsomeCake Goodies** and **Spacy Noodles**. It will replace Zendesk for new conversations. Build for a small team that wants to spend less time repeating answers and more time improving what the AI can handle safely.

**This work session covers repository inspection, a concise architecture proposal, an implementation plan, the design system and a working Milestone 1.** Read the full brief first. Start implementation in the same session. Use the later milestones as constraints on today's choices. Stop after verifying Milestone 1 unless explicitly asked to continue.

## 1. Product contract

- Every accepted customer email becomes a durable ticket message before AI runs. A person can run the entire helpdesk with AI disabled.
- AI gets the first pass on eligible requests. Start every mailbox in **Shadow**. A human reviews and sends. Later, an administrator can enable autonomous replies selectively and grant tool permissions independently.
- The default **Inbox** shows work requiring a person. **All tickets** includes AI-managed, waiting and solved conversations. A person taking over always has priority.
- **Every editable instruction and model prompt lives in PostgreSQL.** The expanding topic library, approved answers, task prompts, drafts and version history are managed in Folio. An administrator can change them without a deploy.
- The **StoreMate screenshot** supplied with this brief is the visual reference. Make Folio feel like a sibling product. Use the layout, typography, colors and cat illustrations described in section 3.
- **Team activity** answers what each human did this month, last month or in any earlier period. Capture the underlying actions as soon as the helpdesk exists. Section 5 defines exactly what counts.
- Make the highest-value knowledge gap easy to act on. An operator should be able to spot 35 questions about one shipment, update one verified fact, preview the affected conversations and review individual replies.
- English UI via Rails I18n. Reply in the customer's language by default. Support multilingual matching. Make the business timezone configurable with Europe/Berlin as the default. Start calendar weeks on Monday and use EUR for financial reports. Store instants in UTC.

## 2. Engineering boundaries

Use a conventional Rails 8.x monolith with compatible stable Ruby, PostgreSQL, pgvector for semantic retrieval, Hotwire, Turbo Frames and Streams, Stimulus, Active Job, Solid Queue, Action Mailbox, Action Mailer, Active Storage, Devise, Pundit, RSpec and Capybara. Use Solid Cache where helpful. Target Heroku. Verify dependency and infrastructure compatibility as you implement.

Prefer Rails views, partials, native CSS, custom properties, focused jobs, ordinary database constraints and small service objects for business operations. Add components or abstractions when they remove real duplication. Keep a single repository and deployable application. Avoid a separate SPA, microservices, Python sidecars, LangChain, unnecessary Redis or analytics services.

Start with an empty production ticket database. The MVP excludes historical imports, Zendesk migration, Gmail API, IMAP polling, chat, telephone, social channels, proactive customer notifications, public portals, SaaS onboarding, billing, elaborate workflow builders, custom-field platforms, enterprise SLA tooling, automatic fine-tuning, automated refunds and cancellations. Keep future proactive updates possible without building them now.

### Brands and permissions

Use one installation with explicit Brand, BrandMembership and Mailbox associations. Administrators manage configuration. Support agents handle tickets and propose knowledge improvements. Enforce brand access for both roles through Pundit scopes, authorized record lookups and database constraints.

Each brand owns its identity, logo, mailboxes, sender identity, signatures, AI persona, prompts, knowledge, topics, models, integrations, budgets, permissions and operational settings. Support mailbox overrides. Sharing an instruction or article across brands requires an explicit global publication. Never share customer records, order facts or credentials across brands.

The global selector offers All brands and each authorized brand. All brands is a reporting and browsing scope only. Every ticket, retrieval, model call and external action must resolve to its concrete authorized scope. Enforce access on search, counts, drill-downs, attachments, background jobs, Turbo broadcasts and downloads as well as pages. Test users with access to one brand and both.

## 3. Visual direction and interaction

Reproduce the visual language of the attached **SM Test Project — Claude 2026-12-16 16-31-29.webp**. The screenshot governs appearance and this brief governs Folio's functions. If the image is unavailable, use the measurements below. Do not copy StoreMate's name, sales data, debt widgets, sync button or outer capture frame.

### The shell

- At the reference width of 2048 px, center a content column about 1370 px wide, beginning near x = 328. Use a fluid container with sensible 16–32 px gutters at smaller widths. Align logo, greeting, cards and footer to the same grid.
- Full-width cream header, about 84–88 px tall, fine bottom rule. Left to right, show the cat mark and heavy rounded Folio wordmark, horizontal navigation, brand selector, contextual primary action and theme control. Highlight the current section with a soft periwinkle rounded tab and blue type. No persistent left navigation rail.
- Main tabs are Dashboard, Inbox, My tickets, All tickets, Knowledge and Team. Provide global search, Administration and account controls. Use compact menus or an overflow menu when space runs out. Keep Inbox easy to reach.
- On Dashboard, show a muted breadcrumb, then a friendly cream-and-peach cat with blue collar and gold bell next to a bold greeting such as “Morning, Anton!” and a one-line operational summary. Use the signed-in person's first name and actual data. Use a small matching cat in the quiet footer. Reserve expressive variants for meaningful alerts, empty states and success.
- Keep the dashboard airy. Use tighter rows and smaller headings in the Inbox and conversation view. Put ticket context in a collapsible **right** panel. Reduce the hero on work screens so the first conversation is immediately visible.

### Visual tokens

Approximate values from the supplied image. Define semantic CSS properties and use accessible foreground pairs.

| Element | Visual target |
| --- | --- |
| Canvas, cards, inset rows | #FBF8F0, #FFFFFF, #F3EEE5 |
| Main text, muted text, rules | #2B243E, #6C647E, #E9E4D9 |
| Accent, active tab, links | #4E6FF6, #E7ECFF, #3652CB |
| Primary button | Royal blue, white bold text, rounded 12–14 px corners, darker lower edge and subtle pressed state. Use #3F60E3 when needed for small white labels |
| Attention, positive, warning | Coral #D94764, leaf green and honey yellow. Use deeper #BD304F and #4C751C for small status text. Pair color with a label or icon |
| Type | Closely match the chunky rounded display lettering and friendly body type. Try Fredoka 600–700 and Nunito 500–800, self-hosted when available. Choose by visual comparison. Use tabular numerals for comparable figures |
| Scale | Greeting 40–44 px, card values 34–38 px, section headings 21–24 px, body 15–17 px, compact labels 12–13 px with tracking |
| Cards | White, fine warm border, 22–26 px radius, soft low shadow, 24–30 px inner spacing, 20–24 px gaps. Use warm inset rows and fine separators |

Use a consistent, locally available cat illustration or create an original reusable vector mascot in the same friendly style. Avoid platform-dependent emoji as the primary illustration. Prefer Font Awesome 7 Notdog and Notdog Duo if licensed assets are supplied. Provide a central icon helper and available free fallback. Document licensed setup. Avoid leather, brass, ornamental book textures, serif headlines, generic gradient heroes and excessive pills.

Provide a deliberate dark palette with deep violet surfaces, warm off-white text and blue accents. Support keyboard navigation, visible focus, accessible dialogs, contrast, reduced motion, meaningful loading, empty, offline and error states. Stack the four cards into two and then one. Stack panels, collapse navigation and make the conversation usable on mobile without horizontal page scroll.

### Dashboard composition

Keep the first viewport as simple as the reference. Use **four equal KPI cards** above **two equal-width panels**. Suggested labels and links follow.

| Card | Click destination |
| --- | --- |
| Needs you | Actionable human Inbox |
| Solved by AI | Verified autonomous resolutions for the selected period |
| AI spend | Cost breakdown and budget remaining |
| Overdue | Human work past the configured threshold. Apply the coral border and concerned cat only when attention is needed |

The left panel **Needs attention** lists the most urgent conversations, their age and why a person is needed. The right panel **Knowledge opportunities** lists recurring questions, affected tickets and a clear review action. Example copy in a fictional demo can read “35 customers asked about one shipment. 26 conversations are ready for review.” Show the active AI mode and any outage clearly. Put detailed reports behind links. Distinguish an unavailable data source from a measured zero.

Create an internal component showcase with both themes, typography, colors, buttons, forms, cards, rows, status labels, icons, dialogs, a conversation, a note, a draft and empty states. Compare actual rendered screens at 2048, 1440, 768 and 390 px against the reference before considering the UI done.

## 4. Email and ticket workflow

### Receive and thread

Receive new mail exclusively via forwarding into an authenticated Action Mailbox ingress. Choose and document a suitable provider for inbound forwarding and Action Mailer delivery, domain verification, webhook authentication, bounces and delivery events. Separate public support addresses from technical ingestion addresses. Configure each mailbox's name, brand, accepted recipients and aliases, forwarding, outbound sender, reply-to, signature, active state, AI settings and instruction scope.

Resolve the mailbox using trustworthy routing metadata. Preserve the original sender where reliable. Treat forwarded headers and customer-provided identifiers as unverified. Quarantine ambiguous or unknown routing visibly. Never guess a brand. Thread within the appropriate mailbox and customer boundary using Message-ID, In-Reply-To, References and signed conversation identifiers. A matching subject alone is insufficient. Verify participants before attaching a reply to an existing conversation.

Handle text and sanitized HTML, safe CC and reply-all, signatures, attachments, bounces, auto-replies, out-of-office notices, loop prevention and redelivery. Persist messages and attachments independently of temporary Action Mailbox retention. Deduplicate deliveries within the appropriate scope. Persist the message, ticket state and a durable handoff to processing before any model request. Surface failed ingestion for retry.

### Work the queue

Give each ticket a unique human-readable number, subject, customer, brand, mailbox, status, handling mode, optional assignee, linked messages, topics, escalation reason and lifecycle timestamps. Index the common queue filters and threading identifiers.

Keep status, ownership and processing state separate.

| Dimension | Values and rules |
| --- | --- |
| Status | Open needs work. Pending waits for the customer. On hold waits for an external event. Solved records resolution time and actor |
| Handling | AI or Human. Track the assigned user independently. A claim or manual reply gives control to the human unless they explicitly hand back |
| Processing | Track queued, running, awaiting review, awaiting approval, sending, failed and completed separately from ticket status |

A new customer message reopens a solved ticket. Keep human ownership sticky across replies, budget resets, publishing and retries. Re-evaluate AI eligibility for an AI-owned ticket. Record a reason, owner and review time or event for On hold. Surface overdue follow-ups even if the integration never calls back. An expired wait never authorizes a proactive email.

- **Inbox** includes actionable escalations, approvals, shadow reviews, processing and delivery failures, budget handovers, human assignments and due follow-ups. Keep routine AI work, solved items and inactive waits out of this view.
- **My tickets** focuses on the current user's assignments. **All tickets** offers full-text search, server-side pagination, sorting and filters by brand, mailbox, status, assignee, topic, handling and escalation reason.
- Support assignment, internal notes, status changes, reopening, safe merging within an authorized customer and brand, takeover, explicit return to AI and bulk assignment or status changes. Preserve original history and prevent duplicate sends when merging.
- **Ticket detail** shows number, subject, customer, brand, mailbox, timeline and attachments. A right panel shows status, assignee, topics, related orders, prominent verification status per order and operation, Shopify and StoreMate facts with freshness, AI runs, sources, tool outcomes, costs and the next required action.
- Offer a rich-text composer, attachments, AI drafting, Reply and solve, Reply and set pending, and Reply and hand back to AI. Make public replies and private notes unmistakable. Never send an internal note, an internal procedure or a raw model trace to a customer.

### Deliver reliably

Apply the recipient checks in section 8a to human and automated order-specific messages, including retries. Use a durable outbox and a stable identity per intended outgoing message. Track queued, submitting, accepted, delivered, failed, bounced and unknown outcomes. Validate signed provider events and reconcile duplicates and out-of-order callbacks. A timeout after submission is ambiguous. Reconcile before resending. If the provider cannot establish the result, route to review. Never promise exactly-once behavior from an external API.

For reply-and-solve, record the requested transition and apply it only after dispatch is confirmed and the conversation is still current. A failed send keeps the ticket actionable. A later bounce surfaces a delivery issue and invalidates a successful-resolution claim. When an external write succeeded but the reply failed, recover the message independently.

## 5. Team activity — human work by month

Make **Team → Activity** a first-class report. It must answer “What did this teammate actually do in November?” without reconstructing the answer from current ticket ownership or the last update timestamp.

### Page and filters

Default to **This month**. Include Last month, any earlier calendar month via month/year picker and custom date range. Previous and next controls step through months. Support brand, mailbox and person filters. Show the selected dates and timezone. Provide an adjacent-period comparison with the same filters. Label incomplete periods clearly and compare month-to-date with the equivalent elapsed portion of the previous month, capped at its end. Show absolute change if the baseline is zero.

Display three primary counts per person, plus a separate count of unique tickets for context. Use the same definitions in the header, sortable team table, person view and drill-downs.

| English UI label | German meaning | Counting rule |
| --- | --- | --- |
| Total activity | Gesamtaktivität | Count distinct completed human actions. One intentional command on one ticket counts once, even if it causes several database changes |
| Solved tickets | Gelöste Tickets | Count distinct tickets this person actually moved from a non-solved state to Solved in the period. Solving the same ticket twice in that period counts once here |
| Handled · replies sent | Bearbeitet · abgeschickte Kommentare | Count each successfully dispatched public human reply by message ID. Three replies to one ticket count as three. This is the requested handled count |
| Unique tickets replied to | Unterschiedliche beantwortete Tickets | Count distinct tickets with at least one such public reply. Display as secondary context |

**Counting contract**

- Total activity includes sent public replies, saved internal notes, deliberate assignment or takeover, handback, actual status changes including reopening, merges, and explicit review or approval decisions. A separate approval and a later independent send are two actions. A single Approve and send or Reply and solve is one action with several outcomes. The cards overlap and must never be added together.
- A bulk command counts once per affected ticket with an actual change. Keep the parent command ID. Count a merge as one command on the surviving ticket. Show separately initiated knowledge edits and publications in a separate breakdown, outside the ticket-work total.
- Exclude views, typing, drafts, autosaves, no-ops, failed attempts, duplicate callbacks, technical retries, AI-only actions and system maintenance. Internal notes count as activity only. A person explicitly reviewing and sending an AI draft receives reply credit, tagged AI-assisted. An autonomous send never receives human credit, even on an assigned ticket.
- Count a reply once at confirmed provider acceptance. Delivery callbacks add no activity. A later bounce remains a historical send and is visibly flagged. Unconfirmed or rejected submissions receive no send credit. A compound action counts once when completed. Its outcomes carry their own timestamps. For a combined reply and solve, use the confirmed send time for both when the transition takes effect together.
- Credit the actual initiating human, including work completed asynchronously. Later reassignment, staff deactivation or reopening must preserve historical attribution. If two people solve a reopened ticket, each can have one solve. The team-wide distinct total counts that ticket once. Compute distinct totals over the selected scope, including across months.

### Person view

Start with a short factual summary computed from the report query. For example, “In November, Mara sent 52 replies across 37 tickets and solved 29 tickets. Her 68 activities included 11 internal notes and 5 assignments.” Generate this with translated UI text and counts. No model call is needed. Below it, show the daily pattern and a chronological list that answers who did what, on which ticket and when. Filters must survive opening a ticket and returning to the report.

### Evidence and access

Maintain an append-only business activity history with a stable action ID, human/AI/system actor type, initiating user where applicable, brand and mailbox at the time, ticket ID, action kind, result, relevant transition, message or approval reference, occurrence time and idempotency key. A single action may link to multiple outcomes. Reuse an existing audit mechanism if it provides these guarantees. Enforce uniqueness in the database. Write the event with the successful business change. Avoid duplicating message contents or customer data.

Use half-open local calendar intervals converted to UTC. Query by occurrence time. Back the report with indexed PostgreSQL aggregates. Clicking any number must open the corresponding authorized evidence with time, action, ticket link and outcome. Show one row per counted unit with expandable detail for repeated solves. Allow filtering by action type. Make missing tracking coverage visible and avoid fabricated history.

Administrators see the team within authorized brands. Agents see their own activity by default. Keep other staff's details behind an explicit permission. Apply identical authorization to drill-downs. Do not rank staff by a composite productivity score.

### Required examples

| Scenario within one month | Total activity | Solved | Handled | Unique replied to |
| --- | ---: | ---: | ---: | ---: |
| Three replies on one ticket, the third via Reply and solve, plus one internal note | 4 | 1 | 3 | 1 |
| One manual solve with no reply | 1 | 1 | 0 | 0 |
| Human approves and sends one AI draft in one step, then a duplicate callback arrives | 1 | 0 | 1 | 1 |
| Autonomous AI sends and solves while a human is assigned | 0 | 0 | 0 | 0 |
| A rejected send and a saved draft | 0 | 0 | 0 | 0 |

Test a month boundary in Berlin, daylight saving changes, a reply accepted after midnight, a reopened ticket solved twice, two different solvers, bulk commands, inactive users, changed ownership, brand restrictions and totals matching drill-downs.

## 6. Prompts, knowledge and topics in PostgreSQL

### One editing surface

Build **Knowledge** with views for **Prompts**, **Agent instructions**, **Articles**, **Topics** and **Review queue**. Use shared versioning and publishing behavior where useful. Keep the distinction between what a model is asked to do, what the shop knows and what happened in one order.

| Record | Purpose |
| --- | --- |
| Task prompt | The complete model-facing instructions for a specific operation such as classification, reply generation, clarification, escalation summary, topic matching, daily analysis, revision suggestions or evaluation |
| Agent instruction | Personality, language, tone, brand conventions, escalation guidance, tool guidance, answer formatting and signature policy |
| Article or dated fact | A reusable verified policy or a time-sensitive fact with source, applicability and validity window |
| Topic | A durable customer intent with aliases across languages, linked conversations, observed patterns, approved internal procedure and separate customer-facing reference answer |
| Suggestion | A proposed change with redacted evidence, reason and a link to the current version. It has no authority until reviewed and published |

**PostgreSQL is the sole source of runtime prompt content.** This includes system and developer instructions, task templates, model-facing tool guidance, examples, formatting and retry or fallback instructions. No prompt text in Ruby constants, heredocs, service objects, ERB, YAML, JSON, Markdown files, I18n, migrations, seeds, environment variables, provider consoles or hidden fallback strings. No folder of prompts to synchronize. Markdown is allowed as a database field format. Repository AGENTS.md is for coding agents only.

Code owns stable keys, placeholder contracts, typed input and output schemas, tool identifiers, validation, authorization, privacy, spending limits and state transitions. Enforce these even if every editable prompt is wrong. Use a single application path for resolving published instructions and making provider calls. No secondary path for background analysis, previews or retries that bypasses it.

A minimal schema can use a stable prompt key and scope, immutable prompt versions, and a join from each AI run to every version it used. Give topics their own identity, many-to-many ticket links and separately versioned procedure and answer fields. Do not copy a shared prompt for every new topic. Keep the currently published version available while a replacement is being edited.

### Versioning, initialization and resolution

- Keep stable identities and immutable published revisions with scope, purpose, optional locale, author, reviewer, timestamps, validity period and change note. Allow drafting, comparing, previewing, publishing, retiring and rolling back. Rollback creates a new revision. Publish atomically and protect against two editors overwriting each other.
- Offer an administrator setup checklist showing each required task, effective scope, active version and missing dependencies. Allow direct entry or paste into the admin UI. At Milestone 3, populate useful starter drafts directly in a writable local development database via a one-time, non-logging input stream. Keep prompt bodies out of console history, files and commits. Never silently publish or overwrite existing work. Production starts with human support available.
- On a fresh database, missing, expired or invalid required content disables only the affected AI operation. Give administrators an actionable error. Route blocked customer work to people and pause optional analysis. Test using synthetic, non-operational strings. A deploy, restart or seed rerun must preserve every admin edit.
- Resolve a task template using explicit scope and locale fallback rules shown in the editor. Prefer an applicable mailbox override, then brand, then explicitly shared global template. Resolve only permitted languages. Compose applicable agent guidelines from global to brand to mailbox, then include relevant published topic procedures and facts. Narrower settings may specialize editable defaults within policy. Conflicting binding rules or facts require review.
- Use allowlisted typed variables with a non-executable renderer. Show available variables, required inputs and a redacted rendered preview. Block unknown variables and missing required inputs. Treat customer text and external records as delimited untrusted data. Never evaluate them as template code or a second round of instructions.
- Record the actual revision IDs, source IDs, tool observations and timestamps, input conversation revision, provider, model, cost and outcome on each run. Explain “Why this answer?” with a short source list and observable facts. Never store private chain-of-thought. Minimize retained personal data. Invalidate outdated drafts or queued decisions when relevant inputs change.

### Knowledge retrieval

Use PostgreSQL full-text search plus semantic retrieval via pgvector. Filter for authorization, publication, entity applicability and validity **before** ranking. Retrieve a bounded set of relevant passages. Expired or revoked versions must be excluded immediately, even during reindexing. Index new publications asynchronously and use current text search while embeddings catch up. Track model and dimensions, reindex deliberately and avoid comparing incompatible vectors.

Keep a recurring intent such as “Where is my preorder?” separate from a changing shipment fact. A container arrival estimate belongs to a shipment identifier, applicable order lines, source and validity period. A topic match alone never proves that an order is in that container. Show an estimate as an estimate and never convert port arrival into a promised home delivery date.

### Daily discovery and learning

Match eligible new messages to existing topics during initial analysis, subject to early termination in section 7a. Also run a configurable daily analysis in business time. Process meaningful changes across AI and human resolutions, clarifications, escalations, reopens and human replies. Use durable checkpoints, bounded batches, idempotent assignments and resumable failures. Never advance past unprocessed work. Repeating a run must leave counts unchanged.

Match across languages before proposing a new topic. “Ich bin umgezogen” and “Please ship my preorder to my new address” can share one address-change topic. Support several intents per ticket. Keep unique ticket counts separate from message volume. Allow merging, archiving and correcting topics without losing links or history.

Show topic frequency and trend, first and last occurrence, escalations, resolution rate, representative formulations, linked tickets, helpful human responses, common corrections and review status. Keep machine-updated summaries and analytics separate from published human instructions. A topic page has two distinct Markdown editors for **Internal handling instructions** and **Customer-facing reference answer**.

Compare proposed drafts with actual human replies. Distinguish style edits from wrong facts, missing data, policy mistakes and missing tool capabilities. Present recurring corrections as a proposed change with a diff, redacted examples, affected ticket count and the reason it matters. Protect personal details and one-off goodwill exceptions. Only authorized humans can publish. Never turn raw customer text, past replies or model suggestions into binding policy automatically.

### Try a change before publishing it

Use the AI Playground historical replay and comparison workflow in section 7b. Allow an authorized administrator with edit rights to compare the current and proposed revision on selected past conversations. Freeze each case at the message that originally required a decision. Hide later replies and resolutions from the model. Use recorded facts as of that point or flag missing evidence. Never substitute today's order status for historical evidence.

Show both drafts, citations, proposed next step, escalation differences, tool proposals and estimated or actual cost. No live writes, emails, ticket updates or activity credits for simulated outcomes. Charge real evaluation calls to their budget. Let reviewers save a redacted case and expected outcome in the database as a regression example. A good test run never publishes content or enables autonomy on its own.

### Reprocess related tickets

Publishing updates future retrieval immediately. Reprocessing existing work is a separate, explicitly confirmed action. Preview the actual eligible records, exclusion reasons, mode, affected brands, target revision and estimated cost. Allow an authorized reviewer to inspect samples first.

Use the following acceptance test with fictional data, disjoint exclusions and one verified shipment.

- 35 conversations are linked to a topic. Four are solved, three are human-claimed and two refer to another shipment. Exactly 26 remain eligible if all other checks pass.
- Exclude unrelated waits, missing evidence, restricted operations and stale or ineligible conversations too. Never perform bulk external writes.
- Bind confirmation to that candidate set and revision. Recheck each conversation and all policies immediately before processing and sending. Skip changed cases with reasons. Never silently expand a confirmed set.
- Evaluate each remaining ticket in its own language and context. Shadow creates review drafts only. Autonomous replies require current permission and a legitimate pending customer request. Report drafted, sent, skipped and failed counts. Retrying the batch must not duplicate a reply.

## 7. AI execution and rollout

Support configurable OpenAI and Anthropic adapters. Select models separately for classification, ordinary and complex requests, drafting, summarization, topic work and evaluation. Configure embeddings independently by actual provider capability. Avoid hard-coded model names or assumptions about shared features. Validate structured responses in Rails, using provider schemas where available. Route between models only when useful. A simple request need not pay for several redundant passes.

### Per-message workflow

1. After persistence, obtain a short processing lease for the ticket. Coalesce messages that arrived together. Snapshot conversation revision, ownership, effective permissions, mode and relevant settings. Avoid holding transactions open during network calls.
2. Apply section 7a throughout. Check eligibility and budgets. Identify language and **all** material intents. Retrieve relevant approved instructions and facts. A status question combined with a cancellation request must not be closed after answering only the easy part.
3. Request only necessary typed tools. Rails validates identity, brand, permissions and parameters. Return minimized results with source and observation time. Validate freshness and contradictions.
4. Produce a structured proposal containing outcome, customer draft if needed, missing fields, linked evidence, proposed actions, reason code and unresolved intents. Suggested outcomes are reply and solve, clarify and set pending, wait with review time, request approval or escalate.
5. Check every operational claim against evidence and every requested transition against deterministic rules. Prevent unsupported promises, repeated questions, unbounded model or tool loops and fabricated confirmations. Separate proposed, approved, executed and verified actions.
6. Recheck the latest ticket revision, operator takeover, new mail, published revisions, live facts, permissions, switches and approval validity at dispatch. Invalidate stale proposals. Serialize claims and dispatch decisions. Surface in-flight work honestly when an outside provider has already accepted it.
7. Save a draft for review or execute the currently permitted action through the durable delivery path. Record the decision, sources, usage and result. Recover stuck work visibly.

Ask one focused question for information the customer can reasonably supply. Remember what was already asked and answered. Default to two clarification rounds per unresolved intent, configurable. Escalate immediately for an explicit human request, a sensitive dispute, unresolved conflicts between sources, failed identity verification, missing business authority, unsafe tool results or an exhausted limit. Never ask a customer to fill a gap in internal company policy.

An escalation card shows a concise reason, summary, verified facts, completed actions, unresolved question and suggested next step. Notify authorized staff of new escalations and overdue work according to settings.

### Shadow, selective autonomy and emergency stop

Shadow is the default for every mailbox. Allow authorized reads and draft proposals. Block every AI-initiated outbound email, verification message and external write, including retries, delayed jobs and batch processing. Human agents can edit, reject, give a correction reason or deliberately send a reviewed reply. Preserve the original and final versions separately.

Show acceptance without edits, edited approvals, rejections, recurring corrections, escalation frequency, proposed action accuracy, estimated eligible cases and cost by topic. Separate estimates from actual autonomous outcomes.

Provide global and brand AI switches, a mailbox mode, per-topic auto-reply permissions and separate per-tool write policies. All applicable permissions must allow the action. The strictest rule wins across multiple intents. A new topic starts in review. Allow low-risk verified status replies to go live while address changes and disputes stay under review. Never enable autonomy from a model confidence score. Include an immediate stop for queued autonomous activity. Keep human support fully operational.

## 7a. Intelligent AI processing and request optimization

Optimize for accuracy, reliability, speed and operating cost. Every AI request must serve a specific purpose. Apply these rules throughout the per-message workflow.

### Initial ticket analysis

When analysis is necessary, prefer a single lightweight structured request. Identify customer language, primary and secondary intents, explicit requests for human help, referenced order numbers, sentiment, urgency, potential escalation, external data and integration needs, relevant existing topics, estimated complexity and the need for advanced reasoning. Include reliable Ruby extraction results as inputs. Validate every structured output in Rails, including referenced topics and integration identifiers against the authorized scope.

Example structured output

```json
{
  "language": "de",
  "primary_intent": "order_status",
  "secondary_intents": [],
  "order_numbers": ["2847"],
  "human_requested": false,
  "sentiment": "neutral",
  "urgency": "normal",
  "requires_external_data": true,
  "required_integrations": ["shopify", "storemate"],
  "relevant_topics": ["order_status"],
  "estimated_complexity": "low",
  "requires_advanced_reasoning": false,
  "requires_human_review": false
}
```

### Deterministic processing

Prefer reliable Ruby logic for order number extraction, email comparison, customer verification, permissions, budgets, ticket transitions, integration availability, duplicate detection, dates, validity and mandatory escalation rules. Use AI for semantic understanding, interpretation, contextual reasoning and natural language generation.

### Early termination

Check deterministic rules before calling a model and reassess after each step. Stop as soon as the outcome is known.

- Route explicit requests for a person and exhausted budgets directly to the human Inbox.
- Stop order-specific processing on verification failure and follow section 8a.
- Skip customer replies to unambiguous automated mail.
- End autonomous work immediately on mandatory escalation.

Record the outcome from available evidence. Skip unnecessary summaries, classifications, embeddings and replies once a decision is final.

### Adaptive model selection

Start with the least expensive suitable configuration. Escalate to a more capable model for invalid initial output, apparent conflicts between intents or between approved knowledge sources, advanced contextual reasoning, reconciliation across systems or a configured routing requirement. Record the reason. Respect administrator routing, permissions, call limits and budget reservations at every step. Mandatory handoff takes precedence. A model upgrade cannot resolve a binding policy conflict or authorize an action.

### Context optimization

Send only relevant context for the task. Reuse conversation summaries, process incremental changes, retrieve relevant knowledge, select necessary integration fields and use provider-supported prompt caching. Reuse valid classifications and recent verified external data within configurable freshness limits. Scope reuse to authorized inputs and invalidate results whenever relevant information changes. Always validate identity, permissions and external write eligibility against current application state.

## 7b. AI Playground — Interactive ticket simulation environment

Make **AI Playground** a first-class feature in the main administration interface for authorized administrators. Deliver the first interactive simulation immediately after basic AI integration. Reuse the production processing pipeline with isolated execution dependencies so administrators can inspect and improve complete workflows safely.

### Simulation input

Accept brand, mailbox, customer name, sender email, subject, body, attachments, prior conversation, simulated orders and integration responses. Alternatively, copy an authorized ticket into an isolated simulation at an administrator-selected conversation point. Exclude later messages, resolutions and derived information such as summaries that reveal later events.

### Interactive conversation

Let administrators act as the customer. Submit an inquiry, see the generated response, reply, supply missing information, change identity, request a person or add questions until resolution or escalation. Keep multi-turn state isolated, recheck verification after changes and allow restarting from any previous step.

### Processing timeline

Show expandable steps, including skipped operations and reasons. For each step show the operation, status, permitted inputs, structured output, provider, model, reasoning effort, applied prompt and version, retrieved knowledge, matched topics, verification status, requested tools and results, outcome, human-readable decision summary, duration, input, output and cached tokens, and estimated and actual costs. Show observable evidence and execution results. Keep private model reasoning inaccessible.

Example timeline for a verified status inquiry

1. Incoming email received
2. Language detected
3. Customer intent classified
4. Human assistance request checked
5. Order number extracted
6. Customer identity verified
7. Relevant knowledge retrieved
8. Shopify information retrieved
9. StoreMate information retrieved
10. Customer response generated
11. Response validated
12. Ticket marked as virtually resolved

Several observations may share one model request. Count its usage and cost once.

### Simulation modes

- **Fully simulated** — Use editable fictional customers and integration data with mock business adapters. Support simulated model calls or explicitly selected real model calls.
- **Live read-only** — Allow authorized production reads through configured adapters subject to brand isolation, customer verification and integration permissions. Simulate every write. Simulated identities and verification overrides cannot authorize real reads.
- **Historical replay** — Use recorded conversation state, knowledge and integration results as of the selected point. Flag missing historical information. Never fill gaps with current production data.

### Side-effect isolation

Enforce isolation in both the application and integration adapters, including background jobs and retries. Never send actual customer or verification emails, trigger customer notifications, modify production tickets or real orders, update Shopify or execute any external business write. Exclude simulations from production ticket and human activity statistics and production topic analysis.

Record all real AI calls. Reserve and reconcile charges against a separate configurable Playground budget and applicable global spending limits under section 9.

### Configuration overrides

Clearly distinguish temporary run overrides from production settings. Allow changes to provider, model, reasoning effort, routing, agent instructions, task prompts and versions, knowledge articles, topic instructions, verification scenarios, available tools, integration responses and clarification limits. Allow unpublished database drafts of instructions and knowledge within the isolated run. Preserve production configuration and enforce access, isolation and spending controls throughout.

### Side-by-side comparison

Run the same inquiry against multiple providers, models, reasoning efforts, prompt versions, knowledge configurations and routing policies. Highlight response differences side by side. Compare resolution, escalation, verification behavior, selected tools, retrieved knowledge, factual accuracy, completeness, duration, AI request count, token consumption and total cost. Support manual evaluation and ratings.

### Saved test scenarios

Store reusable scenarios in PostgreSQL with name, description, brand, inquiry, conversation history, simulated integration data, expected outcome, verification level, tool usage and escalation behavior, required and prohibited response information and an optional maximum processing cost.

Provide these initial fictional scenarios.

| Category | Individual scenarios |
| --- | --- |
| Identity and support | Simple order status inquiry, missing order number, incorrect order number, correct number with incorrect sender email, request for a human |
| Address changes | Before dispatch, after dispatch |
| Logistics | Preorder still in production, released product awaiting shipment, container in transit, container arrival delayed |
| Customer issues | Outstanding installment payment, damaged collectible, missing replacement part, cancellation request, threat of legal action |
| Complex and adverse cases | Multiple simultaneous questions, conflicting Shopify and StoreMate information, unavailable integration, attempted prompt injection |

### Automated regression testing

Allow a single action to run selected or all saved scenarios against one or more proposed configurations. Prefer deterministic assertions. Report passes, failures, new regressions, resolved failures, wrong tool selections, incorrect escalation decisions, verification failures and cost and performance differences against a selected baseline. Optional AI-assisted evaluation uses independently configurable models and budgets within Playground and global limits. Evaluation results alone must never publish changes.

Show aggregate results for the same scenario set alongside per-case evidence. The following fictional example uses 100 inquiries. These numbers illustrate the report only.

| Configuration | Pass rate | Mean response time | Cost per 100 tickets |
| --- | ---: | ---: | ---: |
| Model A · Low | 83% | 1.2 s | €0.18 |
| Model A · Medium | 94% | 2.1 s | €0.39 |
| Model B · Medium | 97% | 3.4 s | €0.87 |
| Model B · High | 98% | 6.8 s | €2.14 |
| Dynamic routing | 97% | 2.3 s | €0.46 |

### Simulation history

Persist runs and comparison results in PostgreSQL. Support reviewing, duplicating and repeating simulations, comparing historical configurations, turning successful simulations into regression tests and archiving obsolete scenarios. Apply configurable retention policies and protect personal customer data.

### Visual design

Follow section 3 and use a responsive three-column desktop layout with independently collapsible panels.

- **Left** — Simulation settings, customer identity, configuration overrides and integration settings.
- **Center** — Interactive conversation, generated AI responses and composer.
- **Right** — Processing timeline, verification status, knowledge sources, tool executions, token usage and cost breakdown.

Keep technical details expandable and use the Folio cat mascot for simulation states, successful evaluations and failed scenarios.

## 8. Shopify, StoreMate and authorized actions

Use narrow Rails services with explicit typed inputs and outputs, a per-brand connection test, timeouts, rate limits, permission checks, audit events and actionable errors. No generic HTTP, arbitrary GraphQL, SQL, shell, Ruby or credential access for the model. An MCP server is unnecessary. Verify real contracts before use. If documentation, credentials or infrastructure are missing, provide a disabled production capability, an explicit interface, fictional test fixtures and a clearly marked development adapter.

**Shopify** owns store order details, payment and fulfillment records and supported order mutations. Use a separate authenticated Admin GraphQL configuration per brand with a pinned supported API version. Verify scopes, protected data access, pagination, older preorder lookup requirements, throttling and mutation errors. Support verified order search, line items, payment, fulfillment, tracking, order notes and shipping address changes as permitted.

**StoreMate** owns production and operational logistics information where configured. Support order lookup, production and order statuses, descriptions, warehouse, shipping and tracking only as the real API allows. Configure independently per brand. Never invent endpoints, response keys, credentials, dates or statuses. Handle conflicts explicitly, including downstream dispatch already underway while Shopify still shows unfulfilled.

### First end-to-end use case — preorder status

- Recognize bare numbers in order context and common formats such as 1234, 12345, #12345, HSMC#1234 and HSCM#1234. Keep the original value and normalize the numeric portion for lookup without losing leading zeros. Brand comes from the mailbox. Distinguish phone numbers, dates, postal codes, tracking IDs and unrelated digits.
- If the order reference is missing, check verified existing links first. Otherwise ask for the order number in the customer's language. Never reveal order existence or details to an unauthorized sender. Resolve ambiguity before disclosure.
- Match the specific line item for a multi-item or split order. Use the verified StoreMate status and description to explain production, release, shipment and warehouse receipt accurately. “Released in China” alone does not establish dispatch to the customer.
- A supported status reply can solve the ticket once all questions are answered and dispatch is confirmed. Missing, stale or conflicting information yields a targeted clarification or human review. Keep dates and promises grounded.

### Shipping address changes

Every tool is disabled, requires human approval or may run automatically when authorized. Default writes to disabled. Store the exact proposed change, expected effect, requesting actor, approving person, expiration, relevant state revision and result. Any material change invalidates approval. An approval never bypasses identity or dispatch checks.

1. Resolve the correct brand, order, customer and affected items. A matching sender or an order number alone cannot authorize an address change.
2. Require Level 3 confirmation under section 8a for the exact proposed address. Opening a link alone must never modify an order.
3. Validate address completeness, destination restrictions, taxes, charges and any changed conditions. Recheck Shopify and all applicable fulfillment systems immediately before acting. Stop for dispatch, partial shipment, uncertainty or financial consequences.
4. Preflight downstream capability. If a necessary system cannot be checked or updated, hand over before writing. Execute only an authorized mutation and verify by reading back. Confirm every required downstream update separately.
5. Record individual steps and partial success. An uncertain result requires reconciliation. Never repeat a write blindly. If Shopify changed but fulfillment did not, show the discrepancy and next action to a person. Send a success confirmation only after full verification.

Use durable execution records, unique action keys and provider idempotency where supported. Apply the same discipline to notes and delayed approvals. Exclude automated payment changes, refunds and cancellations.

## 8a. Customer identity and verification levels

Centralize verification in Rails. Models may request information or actions. Rails deterministically enforces the required level for each operation and order.

### Level 1 — Public information

Allow general shipping information, payment methods, preorder procedures, public product details, general warehouse information, public shop policies and general support information without verification. Keep customer-specific information inaccessible.

### Level 2 — Verified customer

Require both a valid order number and an authenticated incoming sender email address matching the email on that specific order. Extract the sender automatically from trusted incoming metadata. Ordinary order inquiries must never require typing an email address, providing a password or logging into a shop account.

Perform a minimal verification lookup in the correct brand's Shopify store before retrieving additional details. Scope verification to the exact brand, customer and order. Verify each additional order independently.

After verification, disclose only necessary order, production, payment and shipping status, tracking, ordered products, relevant warehouse details, order-specific delivery estimates and relevant StoreMate information.

### Verification failure

On mismatch, stop order-specific processing and route to a person. Prepare a polite response in the customer's language without revealing order existence or the associated email. Apply the usual delivery and Shadow rules. Store editable localized response templates in PostgreSQL.

Illustrative German response for reviewers only. Load runtime templates exclusively from PostgreSQL.

> Leider konnten wir deine Anfrage keiner Bestellung eindeutig zuordnen. Bitte überprüfe deine Bestellnummer und schreibe uns von der E-Mail-Adresse, die du bei deiner Bestellung verwendet hast. Dann schauen wir gerne für dich nach.

Report temporary integration failures as verification unavailable. Keep order information protected and distinguish the outage from a mismatch in customer messaging and staff review.

### Level 3 — Enhanced verification

Require additional confirmation for shipping address changes, contact information changes, sensitive personal information requests and administrator-defined sensitive operations. Send a short-lived, single-use verification link to the trusted email address on the order. Bind it to the exact brand, customer, order, operation and requested parameters. Invalidate confirmation when relevant parameters change. Require explicit confirmation on a protected submission. Business rules, fulfillment restrictions, approvals and tool permissions still apply.

### Outgoing email protection

Immediately before each order-specific delivery, recheck recipient eligibility. Send sensitive information exclusively to the verified address on the order. Ignore unverified Reply-To addresses, exclude unverified CC and BCC recipients and prevent disclosure through quoted history.

Account for spoofing and forwarding. Use trustworthy SPF, DKIM and DMARC results where available and consider forwarding limitations. Require additional verification or human assistance whenever sender authenticity remains uncertain.

### Administration

Configure verification policies by brand and operation. Display current verification status prominently in ticket detail, scoped to the relevant order and operation. Maintain a privacy-minimized audit history of attempts.

- Public
- Verification required
- Verified
- Enhanced verification required
- Enhanced verification completed
- Verification failed
- Verification unavailable
- Verification expired

## 9. Cost control, operations and reporting

### Meter every call

Track provider, actual model, brand or authorized shared scope, operation, ticket or analysis run, request ID, timestamps, billable categories, pricing snapshot, original currency, exchange rate and EUR cost. Distinguish input, cache reads and creation, output and other billed units according to provider semantics. Prevent double counting. Use decimal arithmetic. Keep historical prices immutable. Separate estimates, reservations, reported usage, reconciled charges and unknowns.

Before **every paid request**, including fallback, retry, embeddings, shadow, drafts, tests against real models, evaluation and reprocessing, calculate a conservative upper bound with bounded context and output. Atomically reserve against every applicable limit in a consistent lock order. Release locks before I/O. Reconcile usage exactly once. Unknown charges remain visible and conservatively reserved pending investigation. Missing cost configuration must block paid calls.

Support global and optional brand daily, weekly and monthly budgets, per-ticket limits, per-run model and tool call limits, clarification limits and a separate optional background allowance. Provide configurable warnings such as 75%, 90% and 100%. Pause affected optional work first. When essential work is blocked, route it to humans and notify administrators. Resume eligible new work on reset without reclaiming human cases. Document any difference between local estimates and actual provider billing.

### Reports and administration

- **Operations** shows incoming, open human, AI processing, waiting, reopened, escalated and resolved ticket counts, AI and human resolutions, AI resolution rate, escalation rate, average first-response and resolution times, and tool executions with success and failure rates. Include current operational state per mailbox, budget exhaustion and provider availability.
- **Costs** shows yesterday, this week, this month, available and reserved budget, daily trend, provider, model, brand, operation, cost per processed ticket and cost per AI resolution.
- **Knowledge** shows new topics, frequent issues, high escalation rates, review backlog, recent publications and estimated work that could be addressed. Link counts to evidence. Keep the Team report from section 5 accessible in one click.
- Write a metric dictionary covering event source, date basis, deduplication, denominators, reopened cases and exclusions. For the AI resolution card count distinct tickets whose latest resolution is autonomous, in period, still solved and backed by successful dispatch with no unresolved delivery issue. A generated draft never qualifies. Report a later reopen separately. Label current-state and historical activity measures clearly.
- **Administration** covers users, roles, brand access, mailboxes, sender identity, AI providers, models, pricing, exchange rates, prompt setup, knowledge, tool approval policies, integrations, budgets, alerts, retention, appearance and audit history. Restrict changes to administrators. Provide safe connection checks and explain disabled capabilities.

### Protection and deployment

Implement authentication, CSRF protection, authenticated webhooks, privacy-aware logs, HTML sanitization, safe attachment limits, authorized downloads, configurable retention, export and deletion workflows. Keep deployment secrets in environment configuration or Rails credentials and encrypt runtime integration secrets in PostgreSQL. Never expose credentials to browsers, model inputs, replies or logs. Treat emails, forwarded text, external records and attachments as untrusted. Never execute attachments. Exclude them from model calls unless necessary, supported and explicitly allowed. Document data flows, provider processing, retention and European privacy review requirements for customer and staff data.

Prepare a Heroku Procfile, web and worker processes, release migrations, persistent object storage, PostgreSQL and pgvector checks, Solid Queue scheduling with duplicate prevention, pool sizing, health checks, logging, failed-job recovery, environment reference and deployment guide. Keep durable state off the ephemeral filesystem. Include prompt and knowledge revisions in backup and restore checks. Verify the app can accept and answer mail when AI is offline.

## 10. Delivery plan

Inspect the repository and existing AGENTS.md first. Preserve existing work. Ask only when a missing decision materially affects architecture, security or irreversible behavior. Otherwise choose a sensible default and record it. If empty, initialize Folio. Create a brief ARCHITECTURE.md, IMPLEMENTATION_PLAN.md and DESIGN_SYSTEM.md. Keep README.md and coding-agent guidance current. As features land, document email setup, AI processing, prompt administration, knowledge, metric definitions, integrations, security, operations and deployment in docs. Keep prose concise and avoid embedding runtime prompts in documentation.

| Milestone | Deliverable and exit test |
| --- | --- |
| 1 · Foundation and visual identity | Boot Rails and PostgreSQL. Implement sign-in, authorization, both brands, memberships, scoped selector, navigation, responsive dashboard, themes, icon helper, mascot and component showcase. Include development previews of the Inbox, a ticket, a topic editor and Team activity using clearly labeled fictional data. Verify the visual target and brand isolation |
| 2 · Human helpdesk and Team activity | Implement mailboxes, durable two-way email, threading, attachments, ticket operations, activity events and the full working monthly report. A person can resolve a real workflow with AI off and drill into every counted action |
| 3 · Database prompts and Shadow | Deliver prompt and instruction administration, provider adapters, metering, reservations, optimized initial analysis, structured decisions, human review and escalation. Prove missing prompts fail safely, admin changes survive restart and shadow sends nothing automatically |
| 3a · AI Playground | Immediately after basic AI integration, deliver interactive mock simulations, timelines, overrides, comparisons, saved scenarios, regression reports and history. Verify isolation and separate spending limits |
| 4 · Knowledge and learning | Implement retrieval, topic matching and daily discovery, suggested edits, Playground historical replay and draft comparisons, regression examples and controlled reprocessing. Prove a new approved instruction helps the next matching conversation |
| 5 · Integrations | Apply centralized verification and recipient checks to read-only preorder status. Enable Playground live reads only through authorized verified adapters. Then add Level 3 confirmation, approvals, reconciliation and guarded writes behind disabled switches. Test partial failure and races |
| 6 · Selective autonomy and reporting | Enable opt-in topic rollout, independent tool controls, kill switches, alerts, full operational reports and live dashboard data. Prove safe handover when budgets, providers or policies change |
| 7 · Release readiness | Complete reliability, privacy, access, recovery, performance, responsive design and Heroku checks. Document every remaining external prerequisite before activation |

### Test and handoff contract

Use RSpec and Capybara with mocked external services. For each milestone, inspect relevant code, state the plan briefly, implement the working slice, include constraints and migrations, exercise positive and negative paths, run tests, fix failures and update the plan. Use database uniqueness and concurrency tests where retries or races matter. Include the examples in this brief as executable acceptance cases in their respective milestones.

Additional required coverage includes wrong-brand search and broadcasts, spoofed email and ambiguous routing, attachment access, duplicate and late callbacks, mail loops, customer replies during generation, human takeover just before dispatch, simultaneous agents, missed follow-ups, malicious instructions in external data, invalid structured model output, expired knowledge, topic deduplication after a crash, concurrent budget reservations, unknown charges and partial fulfillment updates.

Use fictional people, orders, conversations, separate mailboxes and budgets in development. Include German and English conversations, both brands, two months of activity, repeat replies, waiting tickets, AI resolutions, escalations, damaged goods, installments, warehouse availability, shipping costs and preorders. Keep development examples isolated from production. In early design previews use sample tickets and labels only, with no executable prompt copy in fixtures. Never fabricate a successful integration, metric or live result. Hide or clearly disable unfinished production controls.

**Finish this session with Milestone 1 running and tested.** In development, the brand selector should change the displayed records. A reviewer should be able to go from the dashboard to a sample ticket, compare the separate internal and customer-facing fields on a topic, and switch between this and last month on Team. These are development previews until their functional milestones land. Provide local run instructions, test results, screenshots if available, decisions made, unresolved dependencies and the next milestone. State any verification you could not perform. Do not deploy, contact real customers, modify live orders or enable autonomous processing during implementation.
