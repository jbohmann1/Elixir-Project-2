# RateLimiter

**Plan**

**-Scaffold a new Mix project.**/n
**-Design a RateLimiter as a GenServer using a token-bucket (rate + capacity).**/n
**-Implement a lazy refill using System.monotonic_time/1.**/n
**-Expose a small, clean API: start_link/1 and allow/2.**/n
**-Write ExUnit tests; iterate until green.**/n
**-(Stretch) Add allow_until/3 and ETS-backed multi-key limiting.**/n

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

