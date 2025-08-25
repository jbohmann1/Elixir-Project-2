# RateLimiter

**Plan**

**-Scaffold a new Mix project.**

**-Design a RateLimiter as a GenServer using a token-bucket (rate + capacity).**

**-Implement a lazy refill using System.monotonic_time/1.**

**-Expose a small, clean API: start_link/1 and allow/2.**

**-Write ExUnit tests; iterate until green.**

**-(Stretch) Add allow_until/3 and ETS-backed multi-key limiting.**

## Installation

If [available in Hex](https://hex.pm/docs/publish), the package can be installed
by adding `rate_limiter` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:rate_limiter, "~> 0.1.0"}
  ]
end
```

Documentation can be generated with [ExDoc](https://github.com/elixir-lang/ex_doc)
and published on [HexDocs](https://hexdocs.pm). Once published, the docs can
be found at <https://hexdocs.pm/rate_limiter>.

