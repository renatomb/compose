# Dozzle

[Dozzle](https://dozzle.dev/guide/authentication/simple) Docker log viewer. Copy .env.example to .env if changing port. Before starting, create the data directory and generate the local users.yml using the official password generator:

```sh
mkdir -p data
read -rs -p 'Dozzle password: ' DOZZLE_PASSWORD; echo
docker compose run --rm --no-deps -T dozzle generate admin --password "$DOZZLE_PASSWORD" > data/users.yml
unset DOZZLE_PASSWORD
docker compose up -d
```

Use Bash for the hidden password prompt and protect data/users.yml. Open http://localhost:8082. Docker socket access is equivalent to privileged host access even with :ro; logs may contain secrets. Actions and shell are disabled. Do not expose publicly; use authenticated HTTPS/VPN. The data directory is ignored by Git.
