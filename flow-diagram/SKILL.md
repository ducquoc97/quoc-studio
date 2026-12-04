---
name: flow-diagram
description: Draw an end-to-end flow of a code, architecture, or process change as a mermaid diagram derived from the code. Use for a code, architecture, or flow change, such as a login with 2FA or an inference pipeline.
---

# Flow diagram

A diagram is evidence only when it comes from the code and shows every exit, not only the happy path. Output a mermaid block (diagrams as code), which GitHub renders.

## Pick the diagram by the question

Terms: flowchart, sequence diagram, state machine, DFD (data flow diagram), swimlane, C4, BPMN, user journey.

| Question | Diagram | Examples |
|---|---|---|
| Who talks to whom over time | Sequence diagram | login, 2FA, API calls |
| States and transitions | State machine | session, order, job |
| How data is transformed end to end | DFD or pipeline DAG | inference: input, preprocess, model, postprocess, output, plus cache, batch, fallback |
| Who is responsible for each step | Swimlane (flowchart with subgraphs) | handoff between teams or services |
| System boundaries | C4 context or container | services, stores, third parties |
| Plain decisions and branches | Flowchart | validation, routing |

To add a question, add a row. Use BPMN or user journey only when the user asks for that notation.

## Steps

1. **List actors and the start and end states.** Done when each actor and each end state is named.
2. **Draw the happy path** from the start to the success end. Done when it runs unbroken.
3. **Add every failure and exit path**: denied, expired, wrong code, timeout, retry, rate limit, partial failure, and cancel. Done when every branch leads to an end state.
4. **Derive nodes from the real code.** Read the code first, never draw from memory. Add a short legend that maps each node to a file or function. Done when every node has an entry.
5. **Check it.** Every branch has an exit, no node is a dead end, and labels use the user's terms, not internal names. Done when a reader can follow every path to an end.
6. **Place it.** Put it in the PR body. If a diagram for this area already exists (for example under `docs/`), update that one and link it instead of adding a second. Done when the PR body or the existing diagram shows it.

The grader checks the diagram against the code, so a node that does not exist in the code is a finding.

## Output

One mermaid block plus the legend, and the question it answers in one line.
