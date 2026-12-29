---
name: executing-plans
description: Use when you have a written implementation plan to execute in a separate session with review checkpoints
compatibility: opencode
---

## What I do

- Load and execute implementation plans task-by-task
- Review plans critically before starting
- Execute tasks with verification checkpoints
- Report completion with evidence

## When to use me

Use this skill when you have a written implementation plan and need to execute it systematically.

## The Process

### Step 1: Load and Review Plan
1. Read plan file
2. Review critically - identify questions or concerns
3. If concerns: Raise with partner before starting
4. If no concerns: Create a todo list to track tasks and proceed

### Step 2: Execute Tasks
For each task:
1. Mark as in_progress
2. Follow each step exactly (plan has bite-sized steps)
3. Run verifications as specified
4. Mark as completed

### Step 3: Complete Development
After all tasks complete and verified:
- Verify tests pass, summarize the changes, and present commit/merge options to the user
- Execute the user's chosen option only after explicit confirmation

## When to Stop and Ask for Help

STOP executing immediately when:
- Hit a blocker (missing dependency, test fails, instruction unclear)
- Plan has critical gaps preventing starting
- You don't understand an instruction
- Verification fails repeatedly

Ask for clarification rather than guessing.

## Remember
- Review plan critically first
- Follow plan steps exactly
- Don't skip verifications
- Stop when blocked, don't guess
- Never start implementation on main/master branch without explicit user consent
