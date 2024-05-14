# Decidim::MinorsAuth

Un modulo che permette l'autenticazione di minorenni di età compresa tra i 16 e i 18 anni attraverso la verifica del codice fiscale.

## Installazione
Aggiungi al tuo Gemfile

```ruby
gem 'decidim-minors_auth'
```

ed esegui dal terminale
```bash
$ bundle install
$ bundle exec rails decidim_minors_auth:install:migrations
$ bundle exec rails db:migrate
$ bundle exec rake assets:precompile
```
## Configurazione
Nelle configurazioni di sistema (/system) abilitare l'autenticazione per i minorenni.
Aggiungere tra i MIME type predefiniti consentiti "text/csv".

Eventualmente abilitare integrazione con decidim-federa con:
```bash
# File: config/inìtializers/decidim-federa-*.rb
config.authorization_handlers =  ["cf_authorization_handler"]
```



## Contributori
Gem sviluppata da [Kapusons](https://www.kapusons.it) per [Pares](https://pares.it).

## Licenza
Vedi [LICENSE-AGPLv3.txt](LICENSE-AGPLv3.txt).