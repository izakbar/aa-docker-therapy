#!/bin/bash
set -e
env_file="./.env"

if test -f "$env_file"; then
    echo "$env_file exists. If you do NOT wish to rebuild your auth now, press Ctrl+C"
    echo If you REALLY wish to wipe all settings - make sure to remove $env_file
    read foo
    source scripts/env.example
    source $env_file
fi

# Functions

setup_password() {
	var=$1
	file=$2

	if [ ! -z "${!var}" ] && [ ! "${!var}" = "%$var%"  ] ; then
#		echo $var exists as "${!var}"
		pass="${!var}"
	else 
		pass=$(openssl rand -hex 24)
	fi
	
	sed -i.bak "s/%$var%/${pass}/g" $file
}

RET=""
setup_variable() {
	prompt=$1
	var=$2
        file=$3

        if [ ! -z "${!var}" ] && [ ! "${!var}" = "%$var%"  ] ; then
#                echo $var exists as "${!var}"
                val="${!var}"
        else
		IFS= read -p "$prompt" val
        fi

        sed -i.bak "s/%$var%/'${val}'/g" $file 
        RET="$val"
}

# MAIN

cp scripts/env.example  $env_file
# setup passwords
setup_password "PROXY_MYSQL_PASS" "$env_file"
setup_password "PROXY_MYSQL_PASS_ROOT" "$env_file"
setup_password "GRAFANA_DB_PASSWORD" "$env_file"
setup_password "GF_SECURITY_ADMIN_PASSWORD" "$env_file"
setup_password "AA_SECRET_KEY" "$env_file"
setup_password "AA_DB_PASSWORD" "$env_file"
setup_password "AA_DB_ROOT_PASSWORD" "$env_file"
setup_password "MUMBLE_ICE_SECRET" "$env_file"
setup_password "MUMBLE_DB_PASSWORD" "$env_file"
setup_password "MUMBLE_SERVER_PASSWORD" "$env_file"
setup_password "MUMBLE_SUPERUSER_PASSWORD" "$env_file"
setup_password "MYSQLD_EXPORTER_PASSWORD" "$env_file"

setup_variable "Enter the display name for your auth instance: " "AA_SITENAME" "$env_file"
setup_variable "Enter the base domain: " "DOMAIN" "$env_file"
DOMAIN=${RET}
setup_variable "Enter the subdomain for auth: " "AUTH_SUBDOMAIN" "$env_file"
AUTH_SUBDOMAIN=${RET}

setup_variable "Enter an email address. This is requested by CCP if there are any issues with your ESI application, and is not used in any other way by AllianceAuth: "  "ESI_USER_CONTACT_EMAIL" "$env_file"

echo "Visit https://developers.eveonline.com/ and create an application with the callback url https://${AUTH_SUBDOMAIN}.${DOMAIN}/sso/callback"

setup_variable  "Enter ESI Client ID: " "ESI_SSO_CLIENT_ID" "$env_file"
setup_variable "Enter ESI Client Secret: " "ESI_SSO_CLIENT_SECRET" "$env_file"

## Ask for Discord ENV
setup_variable "Enter the Discord Guild/Server ID: " "DISCORD_GUILD_ID" "$env_file"
setup_variable "Enter the Discord Bot App ID: " "DISCORD_APP_ID" "$env_file"
setup_variable "Enter the Discord Bot App Secret: " "DISCORD_APP_SECRET" "$env_file"
setup_variable "Enter the Discord Bot Token: " "DISCORD_BOT_TOKEN" "$env_file"

setup_variable "Enter a Kill Tracker Identifier (some random gibberish for zkill: " "KILLTRACKER_QUEUE_ID" "$env_file"

setup_variable "Enter recruitmnent channel d for recruitment threads: " "RECRUIT_CHANNEL_ID" "$env_file"
setup_variable "Enter recruitment group id: " "RECRUITER_GROUP_ID" "$env_file"

setup_variable "Enter killtracker queue id: " "KILLTRACKER_QUEUE_ID" "$env_file"
setup_variable "Enter killstats queue id (must be different to above!: " "KILLSTATS_QUEUE_ID" "$env_file"

source $env_file

cp scripts/setup.base.sql conf/setup.sql

# Create init SQL file for auth database with users
sed -i.bak 's/authpass/'"$AA_DB_PASSWORD"'/g' conf/setup.sql
sed -i.bak 's/grafanapass/'"$GRAFANA_DB_PASSWORD"'/g' conf/setup.sql
sed -i.bak 's/mumblepass/'"$MUMBLE_DB_PASSWORD"'/g' conf/setup.sql
sed -i.bak 's/exporterpass/'"$MYSQLD_EXPORTER_PASSWORD"'/g' conf/setup.sql

# Download Prom Client - If we need to update latest
if [ ! -f ./conf/prom_exporter.py ] ; then
wget -P ./conf/ https://raw.githubusercontent.com/Solar-Helix-Independent-Transport/allianceauth-prom-client/master/prom_exporter.py
chmod 755 ./conf/prom_exporter.py
fi

if [ ! -d mumble-authenticator ] ; then
  git clone https://gitlab.com/allianceauth/mumble-authenticator.git
fi

if [ ! -f ./mumble-authenticator/authenticator.ini ] ; then
echo  check mumble-authenticator/authenticator.ini
cp mumble-authenticator/authenticator.ini.example  mumble-authenticator/authenticator.ini
fi

# Cleanup
rm ${env_file}.bak conf/setup.sql.bak




