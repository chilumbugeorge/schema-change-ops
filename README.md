The process starts in UAT first, then later proceeds to PROD. More documentation regarding the process 

## Installation
The tools is just a git repo, so all you have to do is clone the repo into the directory location of your choice e.g.,

## For Mac Users
```
mkdir -p /data/mysql
cd /data/mysql
git clone git@kakarot.chorse.space:data-infra/DBA/kdba-migrations.git 
ln -s /data/mysql/kdba-migrations/db-migrate.sh /usr/local/bin/db-migrate
```

## Usage
The tool is self guiding, so once the config above is done, or you need to do is run the tool with the command:

```
db-migrate
```

or

```
./db-migrate.sh
```
