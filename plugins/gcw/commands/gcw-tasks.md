# /gcw-tasks

Quick access to the engineering backlog without picking an agent.

The router maps the first argument to a `GCW: Task Manager` operation:

- `/gcw-tasks`→`status` summary for the current project

- `/gcw-tasks list [owner | status | priority]` → filtered list

- `/gcw-tasks create  "" owner= acceptance="<…>" size= priority=` → add a task
- `/gcw-tasks update  =` → edit one field
- `/gcw-tasks close` → mark done; unblock dependents
- `/gcw-tasks drop  ""` → drop with reason

Hand the parsed command to `@GCW: Task Manager`. If the user needs to plan
new work (not just record it), route to `@GCW: Tech Lead` instead.
