---
name: ansible
description: "Use this skill for Ansible-specific automation: writing or reviewing playbooks, roles, collections, inventories, Molecule test scenarios, and ansible-lint checks. Focus on idempotent tasks, FQCN module names, variable precedence, and multi-OS task design. Do not use for Kubernetes manifests, Terraform, plain shell or Python scripts, or other non-Ansible infrastructure tools."
compatibility: opencode
---

## What I do

- Write and review production-ready Ansible playbooks, roles, and collections.
- Design clean inventory structures, group variables, and dynamic configurations.
- Apply strict idempotency patterns, optimal state management, and robust error handling.
- Implement testing workflows using ansible-lint, molecule, and ansible-test.
- Scaffold multi-OS architecture utilizing clean task-splitting design patterns.


## When to use me

Activate this skill when the user mentions Ansible, playbooks, roles, inventories, Molecule, ansible-lint, or Ansible automation. Do not activate for generic infrastructure-as-code, CI/CD, or automation requests unless Ansible is in scope.

## AI Generation Guidelines

When generating Ansible code, the AI must strictly adhere to:
1. **No Explanations First:** Output valid, clean YAML immediately. Keep commentary minimal or inside task names unless requested.
2. **Contextual Variables:** Prefer using `defaults/main.yml` for user-configurable variables and `vars/main.yml` for internal, non-overrideable role constants.
3. **Modern Collections:** Automatically suggest standard collections (e.g., `ansible.posix`, `community.general`, `amazon.aws`) instead of legacy built-ins where appropriate.

## Patterns

### Playbook structure
```yaml
---
- name: Descriptive play name
  hosts: target_group
  become: true

  vars:
    var_name: value

  tasks:
    - name: Descriptive task name
      ansible.builtin.module_name:
        param: value
      notify: handler name

  handlers:
    - name: handler name
      ansible.builtin.module_name:
        param: value
```

### Role directory layout
```
roles/
  role_name/
    tasks/main.yml
    handlers/main.yml
    templates/
    files/
    vars/main.yml
    defaults/main.yml
    meta/main.yml
```

### Multi-OS Task Dynamic Inclusion (Preferred Pattern)
For roles supporting multiple operating systems (RHEL/AlmaLinux, Ubuntu, Windows), dynamically isolate OS-specific tasks into dedicated directories inside `tasks/`. 

*Crucial Note: Directory names are case-sensitive and must exactly match the value returned by `ansible_facts['os_family']` (`RedHat`, `Debian`, `Windows`).*

```yaml
# tasks/main.yml
---
- name: Execute OS-specific tasks dynamically
  ansible.builtin.include_tasks: "{{ ansible_facts['os_family'] }}/main.yml"
```

**Required directory layout for this pattern:**
```text
roles/role_name/tasks/
  ├── main.yml
  ├── RedHat/
  │     ├── main.yml       # Executed on RHEL & AlmaLinux
  │     └── uninstall.yml
  ├── Debian/
  │     ├── main.yml       # Executed on Ubuntu
  │     └── uninstall.yml
  └── Windows/
        ├── main.yml       # Executed on Windows
        └── uninstall.yml
```

### Best practices
- **FQCN Always:** Never use short module names. Always use Fully Qualified Collection Names (e.g., `ansible.builtin.copy`, `ansible.posix.sysctl`).
- **Modern Facts Syntax:** Always use the dictionary-based facts format: `ansible_facts['os_family']` or `ansible_facts['distribution']`. Do **not** use legacy flat variables like `ansible_os_family`.
- **Descriptive Names:** Every task, play, and handler *must* have a clear, lowercase-started or capitalized `name` string for clear `--check` and logging output.
- **Idempotency:** Strictly avoid `ansible.builtin.command` or `ansible.builtin.shell` unless no specialized module exists. If used, always pair with `changed_when` and `failed_when`.
- **Targeted Execution:** Implement meaningful `tags` (e.g., `setup`, `config`, `service`) at the task or block level.
- **Error Resilience:** Use `block/rescue/always` structures for complex multi-step tasks that require cleanup or graceful degradation.
- **Validation:** Code must be compliant with the latest `ansible-lint` rules and ready for `molecule` matrix testing.

### Variable precedence (Lowest to Highest)
Official order from the [Ansible variable precedence docs](https://docs.ansible.com/ansible/latest/playbook_guide/playbooks_variables.html#variable-precedence-where-should-you-put-a-variable) (last wins):

1. Command-line values (`-u`, etc. — not variables)
2. Role defaults (`defaults/main.yml`)
3. Inventory file or script group vars
4. Inventory `group_vars/all`
5. Playbook `group_vars/all`
6. Inventory `group_vars/*`
7. Playbook `group_vars/*`
8. Inventory file or script host vars
9. Inventory `host_vars/*`
10. Playbook `host_vars/*`
11. Host facts and cached `set_facts`
12. Play vars
13. Play `vars_prompt`
14. Play `vars_files`
15. Role vars (`vars/main.yml`)
16. Block vars (for tasks in block only)
17. Task vars (for the task only)
18. `include_vars`
19. Registered vars and `set_facts`
20. Role (and `include_role`) params
21. Include params
22. Extra vars (`-e` via CLI — always wins)

### Common patterns

```yaml
# Conditional with modern OS facts
- name: Install Nginx on RedHat-based systems
  ansible.builtin.package:
    name: nginx
    state: present
  when: ansible_facts['os_family'] == "RedHat"

# Loop with explicit label for clean output
- name: Install required system utilities
  ansible.builtin.package:
    name: "{{ item }}"
    state: present
  loop: "{{ utility_packages }}"
  loop_control:
    label: "{{ item }}"

# Handler notify via listen topic
- name: Copy configuration file
  ansible.builtin.template:
    src: config.conf.j2
    dest: /etc/myapp/config.conf
    mode: '0644'
  notify: "restart myapp"

# handlers/main.yml — listens for the topic above
- name: Restart myapp
  ansible.builtin.service:
    name: myapp
    state: restarted
  listen: "restart myapp"
```
