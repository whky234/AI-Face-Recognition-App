from app.utils.validators import validate_email, validate_employee_id, validate_name


def test_validate_email() -> None:
    assert validate_email("user@example.com")
    assert not validate_email("invalid")


def test_validate_employee_id() -> None:
    assert validate_employee_id("EMP001")
    assert validate_employee_id("STU-2024_01")
    assert not validate_employee_id("A")


def test_validate_name() -> None:
    assert validate_name("John Doe")
    assert not validate_name("J")
