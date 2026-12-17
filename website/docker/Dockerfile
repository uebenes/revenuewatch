# Lokales Abbild des IONOS-Webspace (Apache 2.4 mit .htaccess) für ./do web deploy local.
# Build-Kontext ist website/dist/.
FROM httpd:2.4
RUN sed -i \
      -e 's/^#\(LoadModule rewrite_module\)/\1/' \
      -e 's/^#\(LoadModule headers_module\)/\1/' \
      -e 's/^#\(LoadModule expires_module\)/\1/' \
      /usr/local/apache2/conf/httpd.conf \
 && printf '<Directory "/usr/local/apache2/htdocs">\n    AllowOverride All\n    Require all granted\n</Directory>\n' >> /usr/local/apache2/conf/httpd.conf
COPY . /usr/local/apache2/htdocs/
