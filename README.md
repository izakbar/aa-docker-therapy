# aa-docker-therapy
Docker setup for Alliance Auth as used by Therapy

## History
[Therapy](https://www.sh0ktherapy.space/) were fed up running [AllianceAuth](https://allianceauth.readthedocs.io/) on bare metal, and taking lots of ideas from an old [V0LTA docker repo](https://github.com/voltatek/alliance_auth_docker) this new repo was born.

## TODO 
* Mumble and Mumbleauth do not currently work
* multi discord stuff seems a bit flakey

## What is Setup
* AllianceAuth
    * Loki (logging)
    * Celery results
    * EveOnline SDE
    * ModuleTranslation
    * Django EveUniverse
    * Prometheus setup
    * aa-forum / django-ckeditor-5 
    * aa-simplewiki
    * aa-taskmonitor
    * allianceauth-celeryanalytics
    * aa-top
    * aa-package-monitor
    * aa-timezones
    * allianceauth-corptools
    * allianceauth-corptools-tax-tools
    * aa-charlink
    * allianceauth-auth-stats
    * allianceauth-securegroups
    * aa-statistics
    * allianceauth-blacklist
    * aa-miningtaxes
    * aa-moonminig
    * aa-metenox
    * aa-blueprints
    * allianceauth-invoices
    * aa-buybackprogram
    * aa-moonstuff
    * aa-freight
    * aa-intel-tool
    * aa-fleetpings
    * allianceauth-afat
    * aa-srp
    * aa-killstats
    * fittings
    * aa-opcalendar
    * aa-structures
    * aa-structuretimers
    * aa-sov-timer
    * aa-evescout
    * aa-market-manager
    * allianceauth-discordbot
    * aa-discord-announcements
    * allianceauth-discord-multiverse
    * aa-killtracker
* MySql Database
* Redis
* nginx
    * nginx proxy manager
* Monitoring
    * Prometheus
        * Prometheus target
        * auth target
        * nginx target
        * mysql target
        * redis target
    * Loki
    * Grafana
        * Dashboards
            * Server Monitoring 
            * Wallet
            * Market 
            * Assets
            * Clone locations

## Installation
Clone the Repo to your own server
```
git clone https://github.com/izakbar/aa-docker-therapy.git
```
from aa-docker-therapy directory, run : 
```
./scripts/prepare_env.sh
```
* You will need a domain/subdomain for auth setup and ideally grafana
* You will need an SSO API setup on eveonline developers website https://developers.eveonline.com/
* You will need a discord server (grab the GUILD ID - aka server id from discord)
* You will need a discord bot setting up on https://discord.com/developers/applications

Passwords for databases/grafana/etc will be automatically generated and put into .env file.

Once scripts/prepare_env.sh has been run - config files will be setup and you are ready to go. **This is re-runable and will not destroy your config/passwords**

If you feel you must, you can edit/tune  ```.env```

**It might be useful to have a web based docker management package installed - such as [dockhand](https://dockhand.pro/)**

If you know what you are doing here you might want to run things manually - but there is a convienience script that will pull/build/start/restart/migrate/etc

run ```scripts/RebuildAuth.sh``` to bring pull/build/startup/migrate/collectstatic/etc

run ```docker compose logs -f --tail=20``` 
for some logs (or use web management suite....)

Once this has completed we are now going to create our `SuperUser`

run ```docker compose exec allianceauth_gunicorn python /home/allianceauth/myauth/manage.py createsuperuser```

And we are done!

## Updating Auth

You could edit the AA_DOCKER_TAG in your .env and run ```scripts/RebuildAuth.sh```

If you fancy you could update via pip then restart :
```
docker compose exec -it allianceauth_gunicorn pip install --upgrade allianceauth
scripts/RebuildAuth.sh
```

## Installing Plugins:

To install plugins run the following commands depending on which plugin you are using

### Git
```docker compose exec -it allianceauth_gunicorn pip install git+https://github.com/##########```
Replacing # with the location of the git repo

### PIP
```docker compose exec -it allianceauth_gunicorn pip install ########```
Replacing # with the plugin pip name

### requirements.txt
Add your git or pip module to conf/requirements.txt

Add `'PLUGIN NAME'` to INSTALLED_APPS in your `conf/local.py` settings.

Once done, run ```scripts/RebuildAuth.sh```

## NGinx Proxy setup
Nginx proxy will run on ports 80/443 with admin on port 81.
You will want to add (at least) 2 hosts to your proxy config (navigate to http://yoursitehere:81)
Your main auth site (auth.website.tld) should be created and pointing to nginx:80 - setup SSL using LetsEncrypt if you like
Your grafana site (grafana.website.tld) should be created and pointing to grafana:3000
If you want to expose any more parts - setup here

## Contact
You can contact me in game as Izakbar, or raise an issue on github here, or on [discord](https://discord.com/users/397474014563401739)
