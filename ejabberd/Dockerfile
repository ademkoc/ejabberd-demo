FROM ejabberd/ecs:25.08

USER root

RUN apk add --no-cache python3 py3-pip

RUN pip install --no-cache-dir --break-system-packages pyjwt

COPY jwt_auth.py /etc/ejabberd/jwt_auth.py

RUN chmod +x /etc/ejabberd/jwt_auth.py

RUN mkdir -p /var/log/ejabberd

RUN touch /var/log/ejabberd/jwt_auth.log

RUN chmod 666 /var/log/ejabberd/jwt_auth.log

USER ejabberd
