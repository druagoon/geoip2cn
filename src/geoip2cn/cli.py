"""Command-line interface for the GeoIP pipeline."""

import typer
from pydantic import ValidationError

from geoip2cn.logging_config import setup_logging
from geoip2cn.services.pipeline import build_nftables_pipeline

app = typer.Typer(no_args_is_help=True, add_completion=False)


@app.callback()
def main() -> None:
    """Generate nftables configuration from GeoIP data."""


@app.command()
def render() -> None:
    """Render outputs/nftables.conf using settings from the environment or .env."""
    try:
        setup_logging()
        build_nftables_pipeline().run()
    except ValidationError as exc:
        typer.echo(f"Invalid settings: {exc.error_count()} validation error(s)", err=True)
        raise typer.Exit(code=1) from exc
    except (OSError, RuntimeError, ValueError) as exc:
        typer.echo(str(exc), err=True)
        raise typer.Exit(code=1) from exc
