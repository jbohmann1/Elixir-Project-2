defmodule RateLimiterTest do
  use ExUnit.Case, async: true

  setup do
    :ok
  end

  test "starts full and allows up to capacity" do
    {:ok, pid} = RateLimiter.start_link(rate: 5, capacity: 3)
    assert RateLimiter.allow(pid)
    assert RateLimiter.allow(pid)
    assert RateLimiter.allow(pid)
    refute RateLimiter.allow(pid)  # exhausted
  end

  test "refills over time (lazy) and allows again" do
    {:ok, pid} = RateLimiter.start_link(rate: 2, capacity: 2)
    # consume both
    assert RateLimiter.allow(pid)
    assert RateLimiter.allow(pid)
    refute RateLimiter.allow(pid)

    # wait ~600ms => should accrue ~1.2 tokens (enough for 1)
    Process.sleep(650)
    assert RateLimiter.allow(pid)
    # but likely not enough for two more immediately
    refute RateLimiter.allow(pid, 2)
  end

  test "allow/2 consumes N tokens atomically" do
    {:ok, pid} = RateLimiter.start_link(rate: 10, capacity: 10)
    assert RateLimiter.allow(pid, 4)
    assert RateLimiter.allow(pid, 6)
    refute RateLimiter.allow(pid, 1) # now empty
  end

  test "request larger than capacity is never allowed" do
    {:ok, pid} = RateLimiter.start_link(rate: 100, capacity: 5)
    refute RateLimiter.allow(pid, 6)
    Process.sleep(200)
    refute RateLimiter.allow(pid, 6)
  end

  test "rate=0 behaves as finite bucket" do
    {:ok, pid} = RateLimiter.start_link(rate: 0, capacity: 2)
    assert RateLimiter.allow(pid)
    assert RateLimiter.allow(pid)
    refute RateLimiter.allow(pid)
    Process.sleep(500)
    refute RateLimiter.allow(pid)
  end
end
