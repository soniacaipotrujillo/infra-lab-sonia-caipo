FROM nginx:1.25-alpine
ARG WEB_LABEL=WEB01
RUN echo "<html><head><title>${WEB_LABEL}</title></head><body><h1>${WEB_LABEL}</h1></body></html>" \
    > /usr/share/nginx/html/index.html
EXPOSE 80
