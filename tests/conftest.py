import pytest
import os

@pytest.fixture(scope="session")
def test_env():
    os.environ["DATABASE_URL"] = "postgresql://retail_admin:retail_pass@localhost:5432/retail_oltp"
    yield
