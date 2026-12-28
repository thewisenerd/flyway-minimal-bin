# flyway-minimal-bin

minimal flyway cli from maven central jars, because the official homebrew
package comes out to ~300MB, while core's about 7 MB.

## install

needs `curl` and java 17+.

```sh
git clone https://github.com/thewisenerd/flyway-minimal-bin.git
ln -s "$PWD/flyway-minimal-bin/bin/flyway" ~/.local/bin/flyway
```

## add a driver

pick the `flyway-$db` if necessary, and the jdbc driver for your database from
[flyway-parent][parent], and add them both to the roots in `dependencies.txt`.

then (needs maven):

```sh
./lock.sh
```

[parent]: https://mvnrepository.com/artifact/org.flywaydb/flyway-parent

## AI usage disclosure

this project was created with LLM assistance and human guidance.

## license

MIT
