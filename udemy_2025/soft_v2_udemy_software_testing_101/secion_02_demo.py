def increment(number):
  return number + 1

def decrement(number):
  return number - 1

def is_a_big_number(number):
    if number >= 100:
        return True
    else:
        return False

def test_increment():
    assert increment(1) == 2
    assert increment(-4) == -3
    assert increment(0) == 1

def test_decrement():
    assert decrement(1) == 0
    assert decrement(-4) == -5
    assert decrement(0) == -1

def test_big_number():
    assert is_a_big_number(100) == True
    assert is_a_big_number(99.9) == False
