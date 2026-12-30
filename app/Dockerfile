# Day 2 Module 2. Small base, one port, numeric non-root user.
# Retarget FROM to the approved registry mirror if this pull fails.
# Tag with a version. Never use latest.
FROM nginxinc/nginx-unprivileged:1.27-alpine
USER root
COPY default.conf /etc/nginx/conf.d/default.conf
COPY index.html healthz /usr/share/nginx/html/
USER 101
EXPOSE 8080
