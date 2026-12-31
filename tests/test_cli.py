from typing import TYPE_CHECKING

from typer.testing import CliRunner

from geoip2cn.cli import app

if TYPE_CHECKING:
    from pathlib import Path

    import pytest

runner = CliRunner()


def test_help() -> None:
    result = runner.invoke(app, ["--help"])
    assert result.exit_code == 0
    assert "render" in result.stdout


def test_render_requires_city_whitelist(monkeypatch: pytest.MonkeyPatch, tmp_path: Path) -> None:
    monkeypatch.chdir(tmp_path)
    monkeypatch.setenv("CITY_WHITELIST", "")
    monkeypatch.setattr("geoip2cn.cli.setup_logging", lambda: None)
    result = runner.invoke(app, ["render"])
    assert result.exit_code == 1
    assert "city_whitelist" in result.stderr


def test_render_uses_packaged_template(monkeypatch: pytest.MonkeyPatch, tmp_path: Path) -> None:
    monkeypatch.chdir(tmp_path)
    monkeypatch.setenv("CITY_WHITELIST", "CN|上海|上海市")
    monkeypatch.setenv("ALLOWED_IPS", "203.0.113.4/32")
    monkeypatch.setattr("geoip2cn.cli.setup_logging", lambda: None)
    monkeypatch.setattr(
        "geoip2cn.services.pipeline.extract_ipv4_networks_by_rule",
        lambda provider, rules: tuple(set() for _ in rules),
    )

    result = runner.invoke(app, ["render"])

    assert result.exit_code == 0
    output = (tmp_path / "outputs/nftables.conf").read_text(encoding="utf-8")
    assert "set geoip_whitelist_v4" in output
    assert "203.0.113.4/32" in output
