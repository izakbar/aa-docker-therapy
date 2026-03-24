docker compose pull
docker compose build
docker compose --env-file=.env up -d
sleep 10
docker compose exec allianceauth_gunicorn python /home/allianceauth/myauth/manage.py migrate
docker compose exec allianceauth_gunicorn python /home/allianceauth/myauth/manage.py collectstatic --no-input

docker compose --env-file=.env restart
