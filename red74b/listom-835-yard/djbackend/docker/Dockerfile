
FROM python:3.12
WORKDIR /code

# Install cron
RUN apt-get update && apt-get install -y cron 

ADD requirements.txt /code/
RUN pip install  -r requirements.txt

RUN  chmod -R g+rws  /code

ADD  entrypoint.sh /home
RUN  chmod  +x  /home/entrypoint.sh

# use volume in docker-compose, not this..
# COPY . /code/

ENTRYPOINT ["/home/entrypoint.sh"]

