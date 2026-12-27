# The host's test kit counts database queries through telemetry.
{:ok, _apps} = Application.ensure_all_started(:telemetry)

ExUnit.start()
