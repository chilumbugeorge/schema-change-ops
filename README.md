The process starts in UAT first, then later proceeds to PROD. More documentation regarding the process 

## Installation
The tools is just a git repo, so all you have to do is clone the repo into the directory location of your choice e.g.,

## For Mac Users
```
mkdir -p /data/mysql
cd /data/mysql
git clone git@kakarot.chorse.space:data-infra/DBA/kdba-migrations.git 
ln -s /data/mysql/kdba-migrations/schema-migrate.sh /usr/local/bin/schema-migrate
```

## Usage
The tool is self guiding, so once the config above is done, or you need to do is run the tool with the command:

```
schema-migrate
```

or

```
./schema-migrate.sh
```

## Devs Common Options
For devs, most of the times will involve creating migrations, which is `[Option 1]`. Once in  a while, they might also want to edit their new migration files with `[Option 3]`. The migration file is opened with `vi` text editor by default.

NOTE: When creating a new DB schema e.g., `kraken_xyz_test`, please add the `create database <database-name>` sql in the migration file as well as follows:
```
create database kraken_xyz_test;

use kraken_xyz_test;

create table tb1(id int);
create table tb2(id int);
```

## Creating INFDBA and MR
If a migration will be done in both UAT and PROD, Devs should only create one INFDBA Jira ticket and one MR. DBAs will deploy UAT changes (with git fetch) while keeping the same MR feature without merging it. Once the Devs are done with all the UAT code tests and everything is fine, all they need to do is notify the DBA team in the `cie-dba-external` slack channel to go ahead with the same changes for PROD. So no need for a new INFDBA or MR. 

If the MR is for PROD only, and somehow the changes were directly applied by Devs on their own as they have the ability to do so in UAT, then the DBA will merge the MR right awayas the changes get deployed. 

## Migration File rules
 - A migration file should contain schema changes specific to a single schema.
 - A migration file for a specific schema can contaim multple schema changes
 - If a change is nedded for UAT and PROD, and the schema changes are the same in both environments, one INFDBA and MR would suffice. Just notify the DBA team.
 - Don't forget to add to your MR the info that the tool automatically generates when you create a migration file

## Changing Editor
If you want to use an editor other than vi, please set the EDITOR env variable to the editor you want on this line of code:

```
[?| "$EDITOR" != "" ] && vi=$EDITOR || vi="vi"
```
