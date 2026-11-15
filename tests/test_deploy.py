import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
PROFILES = ("opencode", "openrouter", "copilot", "claude")
MODEL_IDS = {
    "opencode": ["big-pickle", "flint-40b-free", "beam-free", "deepseek-v4.1-flash-free"],
    "openrouter": ["anthropic/claude-sonnet-5.5", "anthropic/claude-opus-5.5", "openai/gpt-6-luna", "openai/gpt-6.1-sol"],
    "github-copilot": ["gpt-6-sol", "gpt-6-luna", "claude-opus-5", "claude-sonnet-5"],
    "anthropic": ["claude-sonnet-5", "claude-opus-5", "claude-haiku-4-5"],
}


class DeployTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(dir="/tmp/opencode")
        self.addCleanup(self.tmp.cleanup)
        self.base = Path(self.tmp.name)
        self.repo = self.base / "repo"
        shutil.copytree(ROOT, self.repo, ignore=shutil.ignore_patterns(".git", "__pycache__"))
        self.home = self.base / "home"
        self.config = self.home / ".config/opencode"
        self.config.mkdir(parents=True)
        self.bin = self.base / "bin"
        self.bin.mkdir()
        self.catalog = self.base / "catalog.json"
        self.models = [
            {"providerID": provider, "id": model, "enabled": True, "type": "chat",
             "capabilities": {"tools": True}, "cost": [{"input": 0, "output": 0}]}
            for provider, models in MODEL_IDS.items() for model in models
        ]
        self.save_catalog()
        self.stub("opencode", 'cat "$TEST_CATALOG"')
        self.stub("alacritty", "exit 0")
        self.stub("kitty", "exit 0")
        self.stub("gtk-update-icon-cache", "exit 0")
        self.stub("update-desktop-database", "exit 0")
        self.env = dict(os.environ, HOME=str(self.home), PATH=f"{self.bin}:{os.environ['PATH']}",
                        XDG_CONFIG_HOME=str(self.home / ".config"),
                        XDG_DATA_HOME=str(self.home / ".local/share"), TEST_CATALOG=str(self.catalog))
        self.env.pop("OPENCODE_CONFIG", None)
        self.env.pop("OPENCODE_CONFIG_CONTENT", None)

    def stub(self, name, body):
        path = self.bin / name
        path.write_text(f"#!/bin/bash\n{body}\n")
        path.chmod(0o755)

    def save_catalog(self):
        self.catalog.write_text(json.dumps({"data": self.models}))

    def deploy(self, profile="copilot", *args):
        return subprocess.run(["bash", str(self.repo / "__deploy.sh"), "--profile", profile, *args],
                              env=self.env, capture_output=True, text=True)

    def assert_success(self, result):
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

    def test_all_four_profiles_deploy_native_v2(self):
        for profile in PROFILES:
            with self.subTest(profile=profile):
                self.assert_success(self.deploy(profile))
                config = json.loads((self.config / "opencode.json").read_text())
                self.assertIn("agents", config)
                self.assertIn("title", config["agents"])
                self.assertIn("permissions", config)
                self.assertIn("servers", config["mcp"])
                for legacy in ("agent", "permission", "small_model", "plugin", "lsp"):
                    self.assertNotIn(legacy, config)
                self.assertEqual(config["model"].split("/")[0], {"copilot": "github-copilot", "claude": "anthropic"}.get(profile, profile))
                self.assertTrue((self.config / "cli.json").exists())
                self.assertFalse((self.config / "tui.json").exists())
                readme = {"opencode": "README_opencode_models.md", "openrouter": "README_openrouter_models.md",
                          "copilot": "README_copilot_models.md", "claude": "README_anthropic_models.md"}[profile]
                self.assertEqual((self.config / "README_models.md").read_bytes(), (self.repo / readme).read_bytes())

    def test_home_profile_is_rejected_without_changes(self):
        result = self.deploy("home")
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(list(self.config.iterdir()), [])

    def test_bad_json_leaves_all_installed_files_untouched(self):
        for name in ("opencode.json", "cli.json", "AGENTS.md", "README_models.md"):
            (self.config / name).write_text("original")
        (self.repo / "models.copilot.json").write_text("{broken")
        result = self.deploy()
        self.assertNotEqual(result.returncode, 0)
        for path in self.config.iterdir():
            self.assertEqual(path.read_text(), "original")

    def test_missing_source_leaves_config_untouched(self):
        (self.config / "opencode.json").write_text("original")
        (self.repo / "README_copilot_models.md").unlink()
        self.assertNotEqual(self.deploy().returncode, 0)
        self.assertEqual((self.config / "opencode.json").read_text(), "original")

    def test_missing_model_does_not_replace_config(self):
        self.models = []
        self.save_catalog()
        (self.config / "opencode.json").write_text("original")
        result = self.deploy()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("model", result.stderr.lower())
        self.assertEqual((self.config / "opencode.json").read_text(), "original")

    def test_paid_model_is_rejected_for_opencode_profile(self):
        for model in self.models:
            if model["providerID"] == "opencode":
                model["cost"] = [{"input": 1, "output": 1}]
        self.save_catalog()
        self.assertNotEqual(self.deploy("opencode").returncode, 0)
        self.assertFalse((self.config / "opencode.json").exists())

    def test_authoritative_sync_includes_complete_skills(self):
        for tree in ("agents", "commands", "skills"):
            extra = self.config / tree / "manual" / ".hidden"
            extra.parent.mkdir(parents=True)
            extra.write_text("remove")
        support = self.repo / "skills/ansible/references/example.txt"
        support.parent.mkdir()
        support.write_text("support")
        stale = self.config / "skills/ansible/stale.txt"
        stale.parent.mkdir(parents=True)
        stale.write_text("remove")
        self.assert_success(self.deploy())
        for tree in ("agents", "commands", "skills"):
            self.assertFalse((self.config / tree / "manual").exists())
        self.assertEqual((self.config / "skills/ansible/references/example.txt").read_text(), "support")
        self.assertFalse(stale.exists())

    def test_terminal_configuration_is_not_managed(self):
        originals = {"kitty/kitty.conf": "font_size 12\n", "alacritty/alacritty.toml": '[font]\nsize = 14\n'}
        for name, content in originals.items():
            path = self.home / ".config" / name
            path.parent.mkdir(parents=True)
            path.write_text(content)
        self.assert_success(self.deploy())
        for name, content in originals.items():
            path = self.home / ".config" / name
            self.assertEqual(path.read_text(), content)
            self.assertEqual(list(path.parent.iterdir()), [path])

    def test_removed_alacritty_options_are_rejected_before_changes(self):
        for flag in ("--alacritty-config", "--no-alacritty-config"):
            with self.subTest(flag=flag):
                self.assertNotEqual(self.deploy("copilot", flag).returncode, 0)
                self.assertEqual(list(self.config.iterdir()), [])

    def test_desktop_launchers_use_kitty(self):
        self.assert_success(self.deploy())
        desktop_dir = self.home / ".local/share/applications"
        for name, options, args in (("opencode", "--class opencode", ""),):
            text = (desktop_dir / f"{name}.desktop").read_text()
            self.assertIn(
                f'Exec="{self.bin / "kitty"}" {options} -o hide_window_decorations=no -o remember_window_size=yes -o placement_strategy=top-left -o window_border_width=2 "{self.bin / "opencode"}"{args}',
                text,
            )
            self.assertIn(f"StartupWMClass={name}", text)
            self.assertNotIn("alacritty", text)
            self.assertNotIn("--command", text)

    def test_missing_kitty_removes_launchers_without_alacritty_fallback(self):
        (self.bin / "kitty").unlink()
        for name in ("bash", "jq", "rsync", "readlink", "dirname", "mkdir", "mktemp", "rm", "cp", "mv", "chmod", "cat"):
            (self.bin / name).symlink_to(shutil.which(name))
        self.env["PATH"] = str(self.bin)
        desktop_dir = self.home / ".local/share/applications"
        desktop_dir.mkdir(parents=True)
        for name in ("opencode", "opencode-web"):
            (desktop_dir / f"{name}.desktop").write_text("old launcher")
        result = self.deploy()
        self.assert_success(result)
        self.assertIn("Kitty not found", result.stdout)
        self.assertEqual(list(desktop_dir.iterdir()), [])

    def test_backups_repeatability_and_atomic_replacement(self):
        (self.config / "opencode.json").write_text("original")
        # An open descriptor keeps the old inode when replacement is atomic.
        with (self.config / "opencode.json").open() as previous:
            self.assert_success(self.deploy())
            self.assertEqual(previous.read(), "original")
        self.assertEqual((self.config / "opencode.json.bak").read_text(), "original")
        first = (self.config / "opencode.json").read_bytes()
        self.assert_success(self.deploy())
        self.assertEqual((self.config / "opencode.json").read_bytes(), first)
        self.assertFalse(list(self.config.glob(".deploy.*")))

    def test_invalid_agent_entry_is_rejected(self):
        source = self.repo / "models.copilot.json"
        profile = json.loads(source.read_text())
        profile["agents"]["build"] = "invalid"
        source.write_text(json.dumps(profile))
        (self.config / "opencode.json").write_text("original")
        self.assertNotEqual(self.deploy().returncode, 0)
        self.assertEqual((self.config / "opencode.json").read_text(), "original")

    def test_missing_dependency_is_detected_before_file_changes(self):
        (self.bin / "bash").symlink_to("/bin/bash")
        self.env["PATH"] = str(self.bin)
        (self.config / "opencode.json").write_text("original")
        result = self.deploy()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("jq is required", result.stderr)
        self.assertEqual(sorted(p.name for p in self.config.iterdir()), ["opencode.json"])
        self.assertEqual((self.config / "opencode.json").read_text(), "original")

    def test_catalog_failure_leaves_installed_files_untouched(self):
        self.stub("opencode", "exit 1")
        (self.config / "opencode.json").write_text("original")
        self.assertNotEqual(self.deploy().returncode, 0)
        self.assertEqual((self.config / "opencode.json").read_text(), "original")
        self.assertEqual(sorted(p.name for p in self.config.iterdir()), ["opencode.json"])

    def test_cache_charges_are_rejected_for_free_profile(self):
        for model in self.models:
            if model["providerID"] == "opencode":
                model["cost"][0]["cache"] = {"read": 1, "write": 1}
        self.save_catalog()
        self.assertNotEqual(self.deploy("opencode").returncode, 0)

    def test_permission_effects_and_internal_tls_are_preserved(self):
        self.assert_success(self.deploy())
        config = json.loads((self.config / "opencode.json").read_text())
        expected = [("atlassian_*", "*", "deny"), ("shell", "*", "allow")]
        expected += [("shell", command + " *", "ask") for command in ("rm", "rmdir", "chmod", "chown", "mv")]
        expected += [("shell", "dd *", "deny"), ("shell", "mkfs*", "deny"), ("shell", "sudo *", "ask")]
        expected += [("shell", "*> /dev/" + device + "*", "deny")
                     for device in ("sd", "vd", "xvd", "nvme", "hd", "mmcblk", "dm-")]
        actual = [(rule["action"], rule["resource"], rule["effect"]) for rule in config["permissions"]]
        self.assertEqual(actual, expected)
        servers = config["mcp"]["servers"]
        self.assertEqual(servers["zabbix"]["environment"]["VERIFY_SSL"], "false")
        self.assertEqual(servers["elk"]["environment"]["ES_SSL_SKIP_VERIFY"], "true")
        self.assertIn("--no-verify-ssl", servers["foreman"]["command"])
        self.assertEqual(servers["fortimanager"]["environment"]["FORTIMANAGER_VERIFY_SSL"], "false")
        for name in ("atlassian", "zabbix", "elk", "foreman", "fortimanager"):
            self.assertTrue(servers[name]["disabled"])

    def test_conflicting_global_jsonc_is_backed_up_and_retired(self):
        conflict = self.config / "opencode.jsonc"
        conflict.write_text('{"model": "old/manual-model"}')
        self.assert_success(self.deploy())
        self.assertFalse(conflict.exists())
        self.assertEqual(conflict.with_name("opencode.jsonc.bak").read_text(),
                         '{"model": "old/manual-model"}')

    def test_jsonc_directory_leaves_installed_config_untouched(self):
        (self.config / "opencode.jsonc").mkdir()
        (self.config / "opencode.json").write_text("original")
        self.assertNotEqual(self.deploy().returncode, 0)
        self.assertEqual((self.config / "opencode.json").read_text(), "original")

    def test_jsonc_backup_directory_leaves_installed_config_untouched(self):
        (self.config / "opencode.jsonc").write_text("old override")
        (self.config / "opencode.jsonc.bak").mkdir()
        (self.config / "opencode.json").write_text("original")
        self.assertNotEqual(self.deploy().returncode, 0)
        self.assertEqual((self.config / "opencode.json").read_text(), "original")

    def test_jsonc_retirement_failure_precedes_config_replacement(self):
        (self.config / "opencode.json").write_text("original")
        (self.config / "opencode.jsonc").write_text("old override")
        self.stub("mv", 'case "$*" in *opencode.jsonc*) exit 1 ;; *) exec /usr/bin/mv "$@" ;; esac')
        self.assertNotEqual(self.deploy().returncode, 0)
        self.assertEqual((self.config / "opencode.json").read_text(), "original")
        self.assertEqual((self.config / "opencode.jsonc").read_text(), "old override")

    def test_non_directory_managed_tree_precedes_config_replacement(self):
        (self.config / "agents").write_text("not a directory")
        (self.config / "opencode.json").write_text("original")
        self.assertNotEqual(self.deploy().returncode, 0)
        self.assertEqual((self.config / "opencode.json").read_text(), "original")

    def test_v2_web_launcher_uses_chrome(self):
        self.assert_success(self.deploy())
        desktop = self.home / ".local/share/applications/opencode-web.desktop"
        self.assertIn("serve --port", desktop.read_text())
        self.assertNotIn("opencode pair", desktop.read_text())

    def test_managed_symlink_is_not_followed(self):
        outside = self.base / "outside"
        outside.mkdir()
        (outside / "keep").write_text("preserve")
        (self.config / "skills").symlink_to(outside, target_is_directory=True)
        self.assertNotEqual(self.deploy().returncode, 0)
        self.assertEqual((outside / "keep").read_text(), "preserve")
        self.assertFalse((self.config / "opencode.json").exists())

    def test_xdg_directories_are_respected(self):
        self.env["XDG_CONFIG_HOME"] = str(self.base / "config")
        self.env["XDG_DATA_HOME"] = str(self.base / "data")
        self.assert_success(self.deploy())
        self.assertTrue((self.base / "config/opencode/opencode.json").exists())
        self.assertTrue((self.base / "data/applications/opencode.desktop").exists())
        self.assertFalse((self.config / "opencode.json").exists())


if __name__ == "__main__":
    unittest.main()
