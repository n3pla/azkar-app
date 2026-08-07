#!/usr/bin/env python3
"""Batch translation through the Claude API, shared by the translate_* tools.

Two callers today: the Hisnul Muslim duas and the hadith behind each dhikr.
Both need the same thing -- send a batch of {id, arabic, english}, get back
{id: translation}, resume where an interrupted run left off -- so it lives in
one place rather than being copied per source.

Set ANTHROPIC_API_KEY. The output file is rewritten after every batch, so a run
that dies halfway keeps what it earned and a re-run only sends what is missing.
"""

import json
import os
import sys
import time
import urllib.error
import urllib.request

API = "https://api.anthropic.com/v1/messages"
MODEL = "claude-opus-4-5"
BATCH = 8  # small enough that one bad batch costs little

LANGUAGES = {"ru": "Russian", "kk": "Kazakh", "tr": "Turkish", "en": "English"}


def api_key():
    key = os.environ.get("ANTHROPIC_API_KEY")
    if not key:
        sys.exit("Set ANTHROPIC_API_KEY.")
    return key


def language_name(code):
    if code not in LANGUAGES:
        sys.exit("Unknown language %r; known: %s" % (code, ", ".join(LANGUAGES)))
    return LANGUAGES[code]


def _request(batch, system, key):
    payload = {
        "model": MODEL,
        "max_tokens": 8000,
        "system": system,
        "messages": [
            {
                "role": "user",
                "content": json.dumps(batch, ensure_ascii=False, indent=1),
            }
        ],
    }
    request = urllib.request.Request(
        API,
        data=json.dumps(payload).encode(),
        headers={
            "content-type": "application/json",
            "x-api-key": key,
            "anthropic-version": "2023-06-01",
        },
    )
    with urllib.request.urlopen(request, timeout=240) as response:
        body = json.load(response)
    text = "".join(b["text"] for b in body["content"] if b["type"] == "text")
    start, end = text.find("{"), text.rfind("}")
    if start < 0 or end < 0:
        raise ValueError("no JSON object in reply")
    return json.loads(text[start : end + 1])


def run(items, out_path, system):
    """[{"id": ..., ...}] -> {id: translation} at out_path, resuming."""
    key = api_key()
    done = {}
    if os.path.exists(out_path):
        with open(out_path, encoding="utf-8") as handle:
            done = json.load(handle)

    pending = [item for item in items if item["id"] not in done]
    print("%d already done, %d to translate" % (len(done), len(pending)))

    for start in range(0, len(pending), BATCH):
        chunk = pending[start : start + BATCH]
        for attempt in range(3):
            try:
                done.update(_request(chunk, system, key))
                break
            except (urllib.error.URLError, ValueError, KeyError) as error:
                print("  batch at %d failed (%s), retrying" % (start, error))
                time.sleep(3 * (attempt + 1))
        else:
            print("  batch at %d giving up" % start)
            continue
        with open(out_path, "w", encoding="utf-8") as handle:
            json.dump(done, handle, ensure_ascii=False, indent=1, sort_keys=True)
        print("  %d/%d" % (min(start + BATCH, len(pending)), len(pending)))

    print("wrote %s (%d entries)" % (out_path, len(done)))
