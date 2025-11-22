# README
Originaliai sukurta Kristupo Stumbrio (https://github.com/Kristonitas)

Normalesnė informacija soon(tm)

## How to setup
1. Get RVM from [here](https://rvm.io/rvm/install)
	1. `gpg --keyserver keyserver.ubuntu.com --recv-keys 409B6B1796C275462A1703113804BB82D39DC0E3 7D2BAF1CF37B13E2069D6956105BD0E739499BDB`
	2. `\curl -sSL https://get.rvm.io | bash -s stable --ruby`
	3. Restart your shell or ssh connection
2. Create symbolic link for `/usr/bin/mkdir` if `which mkdir` reports `bin/mkdir`.
3. `rvm install ruby-2.7.2`, `rvm --default use ruby-2.7.2`
4. `bundle install`  (Make sure it succeeds, otherwise debug individual failures)
5. Create an `application.yml` file in `./config` and symlink it to `/var/www/olimpiados.lt/shared/config`
6. Compile `nginx` and `passenger` using [this guide](https://www.phusionpassenger.com/library/install/nginx/install/oss/tarball/)
7. Create `olimpiados_lt` database, `olimpiados_user` user, grant all privileges on the created database to the user in MariaDB
8. At this point, running `bundle exec cap production deploy` should work.
9. Make sure `/opt/nginx/conf/nginx.conf` server component looks like this, you will probably need to update it:
```
server {
	server_name  olimpiados.lt;
	
	#charset koi8-r;
	
	#access_log  logs/host.access.log  main;
	
	location / {
		root   /var/www/olimpiados.lt/current/public;
		index  index.html index.htm;
		
		passenger_enabled on;
		passenger_app_env production;
	}
	
	# redirect server error pages to the static page /50x.html
	#
	error_page   500 502 503 504  /50x.html;
	location = /50x.html {
		root   html;
	}
}    
```
10. If you ran everything properly, the website should be available on the server's IP.
11. After that you can migrate the DB by using `mysql_dump` and then piping the .sql file to your database 
    -   Make sure apache or any other server is not running using `sudo lsof -i:80`
    -   Images reside in /var/www/olimpiados.lt/shared/public/images
    -   Certbot needs custom nginx path, this command should help `certbot --nginx --nginx-server-root /opt/nginx/conf/ --nginx-ctl /opt/nginx/sbin/nginx`
    -   Extend certificate to www.olimpiados.lt with `sudo certbot certonly --standalone -d olimpiados.lt -d www.olimpiados.lt`

UHhmn... akshually... 🤓👆

Dabar naudojamas toks `/opt/nginx/conf/nginx.conf` failas:
```
#user  nobody;
worker_processes  1;

events {
	worker_connections  1024;
}

http {
	passenger_root /opt/passenger-6.0.19;
	passenger_ruby /home/deployer/.rvm/gems/ruby-2.7.2/wrappers/ruby;

	include       mime.types;
	default_type  application/octet-stream;

	#Maksimalus priimamo failo dydis, keisti galima bet proto ribose
	client_max_body_size 10M;

	sendfile        on;
	keepalive_timeout  65;
	gzip  on;

	# Redirect all HTTP requests (port 80) to HTTPS
	server {
    	listen 80;
    	server_name www.olimpiados.lt olimpiados.lt;
    
    	return 301 https://olimpiados.lt$request_uri;
	}

	# Existing HTTPS server block for olimpiados.lt
	server {
    	listen 443 ssl;
    	server_name olimpiados.lt;
	
		ssl_certificate /etc/letsencrypt/live/olimpiados.lt/fullchain.pem; # managed by Certbot
		ssl_certificate_key /etc/letsencrypt/live/olimpiados.lt/privkey.pem; # managed by Certbot
    	include /etc/letsencrypt/options-ssl-nginx.conf; # managed by Certbot
    	ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem; # managed by Certbot

    	location / {
        	root /var/www/olimpiados.lt/current/public;
        	index index.html index.htm;
        	passenger_enabled on;
        	passenger_app_env production;
    	}

    	# Redirect www.olimpiados.lt to olimpiados.lt
    	if ($host = 'www.olimpiados.lt') {
        	return 301 https://olimpiados.lt$request_uri;
    	}
	}
}
```