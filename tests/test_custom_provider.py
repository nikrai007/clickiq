"""Exercise the same launch arguments and configuration precedence as the Mac app."""

import asyncio
import json

import httpx
import pytest

from clickiq.cli import _config_from_args, build_parser
from clickiq.providers import _http, get_provider
from clickiq.providers.base import Message


@pytest.mark.parametrize("vendor", ["openai-compatible", "anthropic"])
def test_custom_provider_destination_and_key(tmp_path, monkeypatch, vendor):
    config = tmp_path / "settings.toml"
    config.write_text(f'provider = "{vendor}:old"\n[keys]\n{vendor} = "OPENAI_API_KEY"\n')
    prefix = vendor.upper().replace("-", "_")
    key = f"{prefix}_API_KEY"
    endpoint = f"CLICKIQ_{prefix}_BASE_URL"
    spec = f"{vendor}:team/vision"
    args = build_parser().parse_args(
        ["serve", "--config", str(config), "--app-provider", spec, "--provider", spec, "--app-custom-provider"]
    )
    monkeypatch.setenv("OPENAI_API_KEY", "unrelated")
    monkeypatch.delenv(key, raising=False)
    monkeypatch.delenv(endpoint, raising=False)
    with pytest.raises(SystemExit, match="Missing custom provider endpoint"):
        _config_from_args(args)
    monkeypatch.setenv(endpoint, "https://gateway.example/v1")
    assert _config_from_args(args).api_key(vendor) is None
    monkeypatch.setenv(key, "selected")
    cfg = _config_from_args(args)
    assert cfg.provider == spec
    provider = get_provider(cfg.provider, cfg)
    assert provider.base_url == "https://gateway.example/v1"

    def respond(request):
        assert json.loads(request.content)["model"] == "team/vision"
        if vendor == "anthropic":
            assert str(request.url) == "https://gateway.example/v1/messages"
            assert request.headers["x-api-key"] == "selected"
            assert "authorization" not in request.headers
            event = {"type": "content_block_delta", "delta": {"type": "text_delta", "text": "ok"}}
        else:
            assert str(request.url) == "https://gateway.example/v1/chat/completions"
            assert request.headers["authorization"] == "Bearer selected"
            assert "x-api-key" not in request.headers
            event = {"choices": [{"delta": {"content": "ok"}}]}
        end = json.dumps({"type": "message_stop"}) if vendor == "anthropic" else "[DONE]"
        return httpx.Response(200, text=f"data: {json.dumps(event)}\n\ndata: {end}\n\n")

    async def check():
        async with httpx.AsyncClient(transport=httpx.MockTransport(respond)) as client:
            monkeypatch.setattr(_http, "client", lambda _: client)
            assert [text async for text in provider.stream([Message(role="user", content="hi")])] == ["ok"]

    asyncio.run(check())
