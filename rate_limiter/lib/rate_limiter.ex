defmodule RateLimiter do
  @moduledoc """
  Token-bucket rate limiter.

  Options:
    * :rate (required)     — tokens added per second (e.g., 5)
    * :capacity (required) — max tokens bucket can hold (e.g., 10)
  """

  use GenServer

  defstruct [:capacity, :rate, :tokens, :last_refill_ms]

  # ---------- Public API ----------

  @spec start_link(keyword) :: GenServer.on_start()
  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts, name: Keyword.get(opts, :name))
  end

  @doc """
  Attempt to consume `n` tokens (default 1). Returns true if allowed, else false.
  """
  @spec allow(pid | atom, pos_integer) :: boolean
  def allow(server, n \\ 1) when is_integer(n) and n > 0 do
    GenServer.call(server, {:allow, n})
  end

  # ---------- GenServer callbacks ----------

  @impl true
  def init(opts) do
    # Validate required options
    capacity = Keyword.fetch!(opts, :capacity)
    rate     = Keyword.fetch!(opts, :rate)

    now = System.monotonic_time(:millisecond)

    state = %__MODULE__{
      capacity: capacity,
      rate: rate,
      tokens: capacity * 1.0,      # store as float for fractional accrual
      last_refill_ms: now
    }

    {:ok, state}
  end

  @epsilon 1.0e-9

  @impl true
  def handle_call({:allow, n}, _from, state) do
    now = System.monotonic_time(:millisecond)
    state = refill(state, now)

    cond do
      n > state.capacity ->
        # Request is larger than any possible bucket; never allow.
        {:reply, false, state}

      state.tokens + @epsilon >= n ->
        # Consume; guard against tiny negative due to FP error.
        new_tokens = max(state.tokens - n, 0.0)
        {:reply, true, %{state | tokens: new_tokens}}

      true ->
        {:reply, false, state}
    end
  end

  defp refill(%{rate: rate, tokens: tokens, capacity: cap, last_refill_ms: last} = state, now) do
    elapsed_ms = max(now - last, 0)
    added = rate * (elapsed_ms / 1000.0)
    new_tokens = min(cap * 1.0, tokens + added)
    %{state | tokens: new_tokens, last_refill_ms: now}
  end
end
