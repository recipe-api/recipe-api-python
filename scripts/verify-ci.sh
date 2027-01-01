#!/usr/bin/env bash
# engineering-standard v1: local and CI verification
set -euo pipefail
cd "$(dirname "$0")/.."

python3 -m compileall -q -f src
python3 - <<'PY'
from os import environ
from types import ModuleType
from unittest.mock import Mock, patch
import sys

requests = ModuleType("requests")
requests.get = Mock()
requests.get.return_value.ok = True
requests.get.return_value.json.return_value = {"results": []}
dotenv = ModuleType("dotenv")
dotenv.load_dotenv = Mock()
with patch.dict(sys.modules, requests=requests, dotenv=dotenv), patch.dict(environ, RECIPE_API_KEY="rapi_fixture", clear=True):
    from src.client import api_request
    assert api_request("/recipes", {"page": 2}) == {"results": []}
    requests.get.assert_called_once_with("https://recipe-api.com/recipes", params={"page": 2},
                                         headers={"X-API-Key": "rapi_fixture", "Accept": "application/json"})
PY
