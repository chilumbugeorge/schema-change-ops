#!/bin/bash

set -e

SOURCE=${BASH_SOURCE[0]}
while [ -L "$SOURCE" ]; do
  DIR=$( cd -P "$( dirname "$SOURCE" )" >/dev/null 2>&1 && pwd )
  SOURCE=$(readlink "$SOURCE")
  [[ $SOURCE != /* ]] && SOURCE=$DIR/$SOURCE
done
BASEDIR=$( cd -P "$( dirname "$SOURCE" )" >/dev/null 2>&1 && pwd )

[ "$EDITOR" != "" ] && vi=$EDITOR || vi="vi"

cmd_options=("create new migration [**Devs**]" "list existing migrations" "edit existing migration" "view existing migration" "delete existing migration" "list pending migrations" "execute existing migration [DBA]" "copy migration to PROD")
ddl_options=("create database(s)" "create table(s)" "alter table(s)" "drop table(s)" "rename table(s)" "insert data" "update data" "delete data" "create user(s)" "combination of above (some or all)")
namespace_options=("dba-amm-db" "dba-auth-db" "dba-aws-replicas-db" "dba-fsg-db" "dba-historical-trades-db" "dba-internal-db" "dba-kdbatest-db" "dba-main-db" "dba-nft-db" "dba-odin-db" "dba-ref-db" "dba-shard-db" "dba-sloexps-db" "dba-tepp-db" "dba-toki-db" "dba-trades-db" "dba-tt-db" "dba-zeus-db")

# Function to display the namespace menu
show_namespace_menu() {
    echo "Please choose a DB Cluster: "
    for i in "${!namespace_options[@]}"; do
        echo -e "\t$((i + 1))\t ${namespace_options[i]}"
    done
}

# Function to display the namespace menu
show_ddl_menu() {
    echo "Please choose desired schema change action : "
    for i in "${!ddl_options[@]}"; do
        echo -e "\t$((i + 1))\t ${ddl_options[i]}"
    done
}

# Function to display the course action menu
show_cmd_menu() {
    echo "Please choose a migration action : "
    for i in "${!cmd_options[@]}"; do
        echo -e "\t$((i + 1))\t ${cmd_options[i]}"
    done
}

echo -e "\n===================================================================="
echo "Thanks for using the db migration tool."
echo "To server you better, please take time to enter the following prompts."
echo -e "====================================================================\n"

# Choose DBA env
choose_environment() {
    if  [ "$NOMAD_NAMESPACE" = "dba-tools-db" ]
    then
            env=$(echo $NOMAD_META_ENVIRONMENT | cut -d"-" -f 2)
            echo "Environment auto-detected: ${env^^}"
            echo
            return
    fi
    while true; do
        read -p "Please enter 1 for PROD, or 2 for UAT: " choice
        if [[ -z "$choice" ]]; then
            echo "Input cannot be empty. Please try again"
	    continue
        fi

        case $choice in
            1)
                env="prod"
		break
                ;;
            2)
                env="uat"
		break
                ;;
            *)
                echo "Invalid choice, enter either 1 for PROD, or 2 for UAT "
                #exit 1
                ;;
        esac
    done
}

# Function to handle action commands  choice
cmd_choice() {
    local choice=$1
    case $choice in
        1)
            cmd="create"
            ;;
        2)
            cmd="list"
            ;;
        3)
            cmd="edit"
            ;;
        4)
            cmd="view"
            ;;
        5)
            cmd="delete"
            ;;
        6)
            cmd="pending"
            ;;
        7)
            cmd="migrate"
            ;;
        8)
            cmd="copy"
            ;;
        *)
            echo "Invalid choice, please select appropriate number from the above list between 1 and ${#ddl_options[@]}."
	    #exit 1
           ;;
    esac
}

# Function to handle namespace  choice
namespace_choice() {
    local choice=$1
    case $choice in
        1)
            namespace="dba-amm-db"
            ;;
        2)
            namespace="dba-auth-db"
            ;;
        3)
            namespace="dba-aws-replicas-db"
            ;;
        4)
            namespace="dba-fsg-db"
            ;;
        5)
            namespace="dba-historical-trades-db"
            ;;
        6)
            namespace="dba-internal-db"
            ;;
        7)
            namespace="dba-kdbatest-db"
            ;;
        8)
            namespace="dba-main-db"
            ;;
        9)
            namespace="dba-nft-db"
            ;;
        10)
            namespace="dba-odin-db"
            ;;
        11)
            namespace="dba-ref-db"
            ;;
        12)
            namespace="dba-shard-db"
            ;;
        13)
            namespace="dba-sloexps-db"
            ;;
        14)
            namespace="dba-tepp-db"
            ;;
        15)
            namespace="dba-toki-db"
            ;;
        16)
            namespace="dba-trades-db"
            ;;
        17)
            namespace="dba-tt-db"
            ;;
        18)
            namespace="dba-zeus-db"
            ;;
        *)
            echo "Invalid choice, please select appropriate number from the above list between 1 and ${#namespace_options[@]}."
	    exit 1
           ;;
    esac
}

# Function to handle ddl choice
ddl_choice() {
    local choice=$1
    case $choice in
        1)
            ddl="create_database"
            ;;
        2)
            ddl="create_table"
            ;;
        3)
            ddl="alter_table"
            ;;
        4)
            ddl="drop_table"
            ;;
        5)
            ddl="rename_table"
            ;;
        6)
            ddl="insert_data"
            ;;
        7)
            ddl="update_data"
            ;;
        8)
            ddl="delete_data"
            ;;
        9)
            ddl="create_user"
            ;;
        10)
            ddl="multiple_changes"
            ;;
        *)
            echo "Invalid choice, please select appropriate number from the above list between 1 and ${#ddl_options[@]}."
	    exit 1
           ;;
    esac
}

mysql_login=''
update_mysql_access_cmd() {
    U=$1
    H=$2
    P=$3
    #DB=$4
    migfile=$4
    if grep -qi "create database" "$migfile"; then
        #mysql_login=$(mysql -u${U} -h ${H} -p${P} < $migfile) || { echo "You have sql syntax error in your migration"; exit 1; }
        mysql -u${user} -p${P} -h${host} < $BASEDIR/templates/ptc-dsn.sql
        mysql -u${user} -p${P} -h${host} < $BASEDIR/templates/schema_changelog.sql
    else
        echo "Database: $DB"	    
        #mysql_login=$(mysql -u${U} -h ${H} -p${P} $DB < $migfile) || { echo "You have sql syntax error in your migration"; exit 1; }
        mysql -u${user} -p${P} -h${host} < $BASEDIR/templates/schema_changelog.sql
        mysql -u${user} -p${P} -h${host} < $BASEDIR/templates/ptc-dsn.sql
    fi
}

# checks migration file for ddl key words e.g., create database
check_ddl_keywords() {
    local migration_file="$1"
    shift
    local keywords=("$@")  
    local found_keywords=() #

    if [[ ! -f "$migration_file" ]]; then
        echo "File '$migration_file' does not exist."
        return 1
    fi

    for keyword in "${keywords[@]}"; do
        if grep -iq "$keyword" "$migration_file"; then
            found_keywords+=("$keyword")
        fi
    done

    if [[ ${#found_keywords[@]} -gt 0 ]]; then
        for k in "${found_keywords[@]}"; do
            echo "$k"
        done
    else
        echo "Make sure you have appropriate ddl statements in the migration file."
    fi
}

# Get table name and table change info for pt-osc
get_ptosc_migration_info() {
    local migration_file=$1
    local table_name=''
    local change_info=''
    
    while IFS= read -r line; do
        if echo "$line" | grep -iq "ALTER TABLE"; then
	    table_name=$(echo "$line" | grep -ioP '(?<=ALTER TABLE `)[^`]+|(?<=ALTER TABLE )\S+')
	    change_info=$(echo "$line" | grep -oP "(?<=${table_name} ).*")
        fi
    done < $migration_file
    echo "$table_name|$change_info"
}

# Function to check if migration file exists
check_migfile_exists() {
    local migfile="$1"
    local env=$2
    if [[ -e "$migfile" ]]; then
        return 0
    else
        echo "Environment = $env"
        echo "Given migration file not found in $env. Either the migration does not exist at all, or you are in the wrong environment"
        repeat_process
    fi
}

# Function to check if input is prefixed with INFDBA-
check_infdba_input() {
    local input="$1"
    if [[ "$input" == INFDBA-* ]]; then
        return 0
    else
        return 1
    fi
}


# check if input is empty
check_input_exists() {
    local input="$1"
    if [ -n "$string" ]; then
        return 0
    else
        return 1
    fi
}

# process infdba input
process_infdba_input() {
    while true; do
        read -p "Enter INFDBA for this migration e.g., INFDBA-XXXX: " infdba

        if check_infdba_input "$infdba"; then
            #echo "Valid input: $user_input"
            break
        else
            echo "Invalid input. Missing prefix <INFDBA->. Please try again e.g., INFDBA-XXXX"
        fi
    done
}

# format alter statements in consecutive lines into a single line
format_alter_stmts(){
    migration_file=$1
    alter_line=""
    in_alter=0

    while IFS= read -r line; do
        if echo "$line" | grep -qi "ALTER"; then
            if [ $in_alter -eq 0 ]; then
                alter_line="$line"
                in_alter=1
            else
                alter_line="$alter_line $line"
            fi
        elif [[ "$line" =~ ";" ]] && [ $in_alter -eq 1 ]; then
            alter_line="$alter_line $line"
            echo "$alter_line" 
            in_alter=0 # Reset for next ALTER statement
            alter_line="" 
        elif [ $in_alter -eq 1 ]; then
            alter_line="$alter_line $line"
        else
            echo "$line"
        fi
    done < $migration_file > ${migration_file}.tmp && mv ${migration_file}.tmp $migration_file
}

choose_environment

base_migrationsdir="$BASEDIR/migrations"
envdir="$base_migrationsdir/$env"

repeat_process(){
    echo -e "\n"	
    read -p "Do you want to perform another transaction? (yes/no): " choice
    if [ "$choice" = "yes" ] || [ "$choice" = "y" ]; then
        choose_environment
        envdir="$base_migrationsdir/$env"
        echo "ENVIRONMENT = $env"
	start_self_guide_process
    else
        echo "Good bye"
        exit 0
    fi
}

get_infdba(){
    file_acess=$1	
    process_infdba_input
    infdbadir=$(find "$envdir" -type d -name "$infdba" 2>/dev/null)
    versiondir=$(basename "$infdbadir")
    if [ -n "$infdbadir" ]; then
        if [ -z "$(ls -A $infdbadir)" ]; then
            echo "No migrations found for $infdba"
	    repeat_process
	else
            file_count=$(find $infdbadir -maxdepth 1 -type f | wc -l)
            
            if [ "$file_count" -eq 1 ] && [ "$file_acess" == "edit" ]; then
                $vi $infdbadir/*
		repeat_process
            elif [ "$file_count" -eq 1 ] && [ "$file_acess" == "view" ]; then
                cat $infdbadir/*
		repeat_process
            elif [ "$file_count" -eq 1 ] && [ "$file_acess" == "delete" ]; then
                rm -rf $infdbadir &&
		echo "Migration dir $infdba have been deleted together with all its existing migrations"	
		repeat_process
	    else
		echo "Listing migration files for $infdba:"    
	        ls -1 "$infdbadir"	    
                #repeat_process
            fi		
        fi
    else
        echo "Migration directory $infdba not found in $envdir."
        echo "Make sure the $infdba was previously created for $env, "
	repeat_process
    fi
}

update_schema_change(){
    local migration_file=$1
    if grep -qi "create database" "$migration_file"; then
        if grep -qi "create database if not exists" "$migration_file"; then
            :
        else
            newstr="CREATE DATABASE IF NOT EXISTS"
            while IFS= read -r line; do
               #echo "${line//CREATE DATABASE/$newstr}" || echo "${line//create database/$newstr}"
		if echo "$line" | grep -q "CREATE DATABASE"; then
	            echo "${line//CREATE DATABASE/$newstr}"		 
                else
	            echo "${line//create database/$newstr}"
                fi
            done < $migration_file > ${migration_file}.tmp && mv ${migration_file}.tmp $migration_file
        fi
    fi

    if grep -qi "create table" "$migration_file"; then
        if grep -qi "create table if not exists" "$migration_file"; then
            :
        else
            newstr="CREATE TABLE IF NOT EXISTS"
            while IFS= read -r line; do
                #echo "${line//CREATE TABLE/$newstr}" || echo "${line//create table/$newstr}"   
		if echo "$line" | grep -q "CREATE TABLE"; then
	            echo "${line//CREATE TABLE/$newstr}"		 
                else
	            echo "${line//create table/$newstr}"
                fi
            done < $migration_file > ${migration_file}.tmp && mv ${migration_file}.tmp $migration_file
        fi
    fi

    if grep -qi "create index" "$migration_file"; then
        if grep -qi "create index if not exists" "$migration_file"; then
            :
        else
            newstr="CREATE INDEX IF NOT EXISTS"
            while IFS= read -r line; do
               #echo "${line//CREATE INDEX/$newstr}" || echo "${line//create index/$newstr}"
		if echo "$line" | grep -q "CREATE INDEX"; then
	            echo "${line//CREATE INDEX/$newstr}"		 
                else
	            echo "${line//create index/$newstr}"
                fi
            done < $migration_file > ${migration_file}.tmp && mv ${migration_file}.tmp $migration_file
        fi
    fi

    if grep -qi "drop database" "$migration_file"; then
        if grep -qi "drop database if exists" "$migration_file"; then
            :
        else
            newstr="DROP DATABASE IF EXISTS"
            while IFS= read -r line; do
               #echo "${line//DROP DATABASE/$newstr}" || echo "${line//drop database/$newstr}"
		if echo "$line" | grep -q "DROP DATABASE"; then
	            echo "${line//DROP DATABASE/$newstr}"		 
                else
	            echo "${line//drop database/$newstr}"
                fi
            done < $migration_file > ${migration_file}.tmp && mv ${migration_file}.tmp $migration_file
        fi
    fi

    if grep -qi "drop table" "$migration_file"; then
        if grep -qi "drop table if exists" "$migration_file"; then
            :
        else
            newstr="DROP TABLE IF EXISTS"
            while IFS= read -r line; do
               #echo "${line//DROP TABLE/$newstr}" || echo "${line//drop table/$newstr}"
		if echo "$line" | grep -q "DROP TABLE"; then
	            echo "${line//DROP TABLE/$newstr}"		 
                else
	            echo "${line//drop table/$newstr}"
                fi
            done < $migration_file > ${migration_file}.tmp && mv ${migration_file}.tmp $migration_file
        fi
    fi

    if grep -qi "alter table" "$migration_file"; then
        if grep -qi "add column if not exists" "$migration_file"; then
            :
        else
            newstr="ADD COLUMN IF NOT EXISTS"
            while IFS= read -r line; do
              # echo "${line//ADD COLUMN/$newstr}" || echo "${line//add column/$newstr}"
		if echo "$line" | grep -q "ADD COLUMN"; then
	            echo "${line//ADD COLUMN/$newstr}"		 
                else
	            echo "${line//add column/$newstr}"
                fi
            done < $migration_file > ${migration_file}.tmp && mv ${migration_file}.tmp $migration_file
        fi

        if grep -qi "drop column if exists" "$migration_file"; then
            :
        else
            newstr="DROP COLUMN IF EXISTS"
            while IFS= read -r line; do
               #echo "${line//DROP COLUMN/$newstr}" || echo "${line//drop column/$newstr}"
		if echo "$line" | grep -q "DROP COLUMN"; then
	            echo "${line//DROP COLUMN/$newstr}"		 
                else
	            echo "${line//drop column/$newstr}"
                fi
            done < $migration_file > ${migration_file}.tmp && mv ${migration_file}.tmp $migration_file
        fi

        if grep -qi "modify column if exists" "$migration_file"; then
            :
        else
            newstr="MODIFY COLUMN IF EXISTS"
            while IFS= read -r line; do
               #echo "${line//MODIFY COLUMN/$newstr}" || echo "${line//drop column/$newstr}"
		if echo "$line" | grep -q "MODIFY COLUMN"; then
	            echo "${line//MODIFY COLUMN/$newstr}"		 
                else
	            echo "${line//modify column/$newstr}"
                fi
            done < $migration_file > ${migration_file}.tmp && mv ${migration_file}.tmp $migration_file
        fi

        if grep -qi "change column if exists" "$migration_file"; then
            :
        else
            newstr="CHANGE COLUMN IF EXISTS"
            while IFS= read -r line; do
               #echo "${line//CHANGE COLUMN/$newstr}" || echo "${line//drop column/$newstr}"
		if echo "$line" | grep -q "CHANGE COLUMN"; then
	            echo "${line//CHANGE COLUMN/$newstr}"		 
                else
	            echo "${line//change column/$newstr}"
                fi
            done < $migration_file > ${migration_file}.tmp && mv ${migration_file}.tmp $migration_file
        fi
        if grep -qi "add index if not exists" "$migration_file"; then
            :
        else
            newstr="ADD INDEX IF NOT EXISTS"
            while IFS= read -r line; do
               #echo "${line//ADD INDEX/$newstr}" || echo "${line//add index/$newstr}"
		if echo "$line" | grep -q "ADD INDEX"; then
	            echo "${line//ADD INDEX/$newstr}"		 
                else
	            echo "${line//add index/$newstr}"
                fi
            done < $migration_file > ${migration_file}.tmp && mv ${migration_file}.tmp $migration_file
        fi

        if grep -qi "drop index if exists" "$migration_file"; then
            :
        else
            newstr="DROP INDEX IF EXISTS"
            while IFS= read -r line; do
               #echo "${line//DROP INDEX/$newstr}" || echo "${line//drop index/$newstr}"
		if echo "$line" | grep -q "DROP INDEX"; then
	            echo "${line//DROP INDEX/$newstr}"		 
                else
	            echo "${line//drop index/$newstr}"
                fi
            done < $migration_file > ${migration_file}.tmp && mv ${migration_file}.tmp $migration_file
        fi
    fi
}

prod_schema_name_cleanup(){
    migdir=$1
    find $migdir -type f -exec bash -c '
    for migfile; do
        while IFS= read -r line; do
            echo "${line//_test/}" >> "$migfile.tmp"
        done < "$migfile"
        mv "$migfile.tmp" "$migfile"
    done
    ' bash {} +
}

start_self_guide_process() {
if [ "$env" == "uat" ] || [ "$env" == "prod" ]; then

    show_cmd_menu
    while true; do
        read -p "Enter your choice [1-${#cmd_options[@]}]: " user_cmd_choice
        if [[ "$user_cmd_choice" -ge 1 && "$user_cmd_choice" -le ${#cmd_options[@]} ]]; then
            break
	else
	    echo "Invalid choice. Enter your choice [1-${#cmd_options[@]}]"
	fi    
    done
    cmd_choice "$user_cmd_choice"
         
    now=$(date +%Y%m%d%H%M%S)
    if [ "$cmd" == "create" ]; then
	# get namespace	
        show_namespace_menu
	while true; do
            read -p "Enter your choice [1-${#namespace_options[@]}]: " user_namespace_choice
            if [[ "$user_namespace_choice" -ge 1 && "$user_namespace_choice" -le ${#namespace_options[@]} ]]; then
                break
	    else
	        echo "Invalid choice. Enter your choice [1-${#namespace_options[@]}]"
	    fi    
        done
        namespace_choice "$user_namespace_choice"
            
	# get ddl sqlcfor the migration
        show_ddl_menu
	while true; do
            read -p "Enter your choice [1-${#ddl_options[@]}]: " user_ddl_choice
            if [[ "$user_ddl_choice" -ge 1 && "$user_ddl_choice" -le ${#ddl_options[@]} ]]; then
                break
	    else
	        echo "Invalid choice. Enter your choice [1-${#ddl_options[@]}]"
	    fi    
        done
        ddl_choice "$user_ddl_choice"

        echo -e "\n===================================================================="
        echo " Make sure all ddl in a *.sql migration file belong to the same database."
        echo " Otherwise create separate migration files if INFDBA includes multiple databases"
        echo -e "====================================================================\n"

	    # get infdba and schema related info
	    #read -p "Enter INFDBA for this migration e.g., INFDBA-XXXX: " infdba
	    process_infdba_input
	    read -p "Enter DB Schema name. Schema always starts with <company_*> e.g. company_trade_test: " database

	    #table_info="${$table// /_}"
            infdbadir="$envdir/$namespace/$infdba"
	    mkdir -p $infdbadir
            migration_file=$now"__"$database"__"$ddl.sql
            touch $infdbadir/$migration_file &&
            echo "-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema" >> $infdbadir/$migration_file
            echo "-- DO NOT include database names e.g, company_accounts_test.deposits when making table changes. Table name is enough" >> $infdbadir/$migration_file
	    echo "CREATE DATABASE IF NOT EXISTS ${database} ;"  >> $infdbadir/$migration_file 
	    echo "USE ${database} ;"  >> $infdbadir/$migration_file 
            $vi $infdbadir/$migration_file &&
            update_schema_change "$infdbadir/$migration_file"
            echo "Migration has been created. $migration_file"
            echo "****************************************"
            echo -e "*COPY* THE INFO BELOW AND ADD IN YOUR MR"
            echo "****************************************"
	    echo "Environment: $env"
            echo "DB Cluster: $namespace"
            echo "DB Schema : $database"
            echo "INFDBA : $infdba"
            echo "Migration file: $migration_file"
	    echo -e "\n**********"
            echo -e "You can track status of this schema change request (MR) in Slack channel cie-dba-schema-schange-notifications"
            echo "Feel free to get in touch with the DBA team for advice/assistance through another Slack channel at #cie-dba-external "
	    repeat_process
        elif [ "$cmd" == "edit" ]; then
	    get_infdba "edit"
            while true; do
	        read -p "Copy and enter the *.sql migration file to edit from the list above : " migration
	        migration_file=$(find "$envdir" -type f -name "$migration")
                if [ -n "$migration_file" ]; then
	            $vi $migration_file
                    repeat_process	        	    
	        else
            	    echo "Migration file $migration not found. Make sure you entered the correct $env migration file from the list above."
                fi		
            done		
        elif [ "$cmd" == "view" ]; then
	    get_infdba "view"
            while true; do
	        read -p "Copy and enter the *.sql migration file to view from the list above: " migration
	        migration_file=$(find "$envdir" -type f -name "$migration")
 
                if [ -n "$migration_file" ]; then
	            cat $migration_file
     	    	    repeat_process
	        else
	            echo "Migration file $migration not found. Make sure you entered the correct $env migration file from the list above."
                fi		
	    done	
        elif [ "$cmd" == "list" ]; then
	    #read -p "Enter INFDBA for this migration e.g., INFDBA-XXXX: " infdba
	    get_infdba	
            repeat_process
        elif [ "$cmd" == "copy" ]; then
            if [ "$env" == "prod" ]; then
                echo "You can only run his command from UAT, so please pick UAT as environment"
                repeat_process
            else
                while true; do
	            read -p "Enter INFDBA to copy from UAT to PROD e.g., INFDBA-XXXX: " infdba
	            infdba_dir=$(find "$envdir" -type d -name "$infdba")
                    if [ -n "$infdba_dir" ]; then
                        prod_copy=$(echo $infdba_dir | sed 's/uat/prod/')
                        if [ -d "$prod_copy" ]; then
                            echo "PROD copy of this migration folder already exists"
                            repeat_process
                        else
                            cp -a "$infdba_dir" "$prod_copy"
                            for file in ${prod_copy}/*_test*; do mv "$file" "${file//_test/}"; done
                            prod_schema_name_cleanup "${prod_copy}"
	                    echo "New prod copy: ${prod_copy}"
                            ls -1 "${prod_copy}"
                            #echo "SORRY. THIS FEATURE IS NOT READY YET AND STILL BEING TESTED :("
                            repeat_process	        	    
                        fi
	            else
            	        echo "INFDBA $infdba not found in UAT. You can only run his command from UAT"
                    fi		
                done		
            fi
        elif [ "$cmd" == "delete" ]; then
	    get_infdba	"delete"
            while true; do
	        read -p "Copy and enter the *.sql migration file to delete from the list above: " migration
	        migration_file=$(find "$envdir" -type f -name "$migration")
 
                if [ -n "$migration_file" ]; then
	            rm $migration_file &&
	            echo "Migration file $migration has been deleted"		    
     	    	    repeat_process
	        else
	            echo "Migration file $migration not found. Make sure you entered the correct $env migration file from the list above."
                fi		
	    done	
        elif [ "$cmd" == "pending" ]; then
	    while true; do
                read -p "Enter dba $env username: " user
	        if [ -n "$user" ]; then
                    break
                else
		    echo "Input cannot be empty. Please try again"
	        fi	
	    done    	    

	    while true; do
                read -p "Enter $env db hostname: " host
	        if [ -n "$host" ]; then
		    break
	        else
	            echo "Input cannot be empty. Please try again"
		fi
	    done	

	    while true; do
                read -p "Enter $env db schema name: " db
	        if [ -n "$db" ]; then
		    break
	        else
	            echo "Input cannot be empty. Please try again"
		fi
	    done	

	    while true; do
                read -p "Enter $env INFDBA e.g., INFDBA-XXXX: " infdba
	        if [ -n "$infdba" ]; then
		    break
	        else
	            echo "Input cannot be empty. Please try again"
		fi
	    done	
	    #process_infdba_input
            read -p 'Enter DB password:' -s PASSWD
            echo
            P=$PASSWD

	    db_check=$(mysql -u"${user}" -p"${P}" -h"${host}" -e "show databases like '${db}'")

	    if [ -z "$db_check" ]; then
                echo "Specified DB $db not found. Make sure you entered the correct host or db name"
		exit 1
	    fi	

            if [ -n "$user" ] && [ -n "$host" ] && [ -n "$db" ] && [ -n "$P" ]; then
	       infdbadir=$(find "$envdir" -type d -name "$infdba")
               if [ -d "$infdbadir" ]; then
                   for file_name in "$infdbadir"/*; do
                       migration_file=$(basename "$file_name")
                       query="SELECT COUNT(*) FROM SCHEMA_CHANGELOG WHERE migration_file = '$migration_file'"
                       result=$(mysql -u ${user} -p${P} -h${host} -D ${db} -se "${query}")
                       if [ "$result" -gt "0" ]; then
			   echo "EXECUTED: $migration_file"    
                       else
                           echo "Pending :" $migration_file
                       fi
                   done
	           repeat_process
               else
                   echo "migration directory $infdba not found. Make sure you entered the correct INFDBA"
                   exit 1
                fi
            fi		    
        elif [ "$cmd" == "migrate" ]; then
            txn_status="Executed"
	    ddl_keywords=("create database" "create table" "alter table" "drop table" "rename table")
	    while true; do
                read -p "Enter dba $env username: " user
	        if [ -n "$user" ]; then
                    break
                else
		    echo "Input cannot be empty. Please try again"
	        fi	
	    done    	    

	    while true; do
                read -p "Enter the *.sql migration file (Included in MR): " migration
	        if [ -n "$migration" ]; then
		    break
	        else
	            echo "Input cannot be empty. Please try again"
		fi
	    done	

            read -p 'Enter DB password:' -s PASSWD
            echo
            P=$PASSWD

	    migration_file=$(find "$envdir" -type f -name "$migration") 
            
            # check with function below if the migration file
            check_migfile_exists "$migration_file" "$env"

            db_namespace=$(echo $migration_file | grep -o 'dba-[^-]*-db')     
            db_cluster=$(echo $db_namespace | awk -F'-' '{print $2}')
 
            if [[ $env == "uat" ]]; then
                host="master.mariadb-proxy-${db_cluster}-dba-proxies-db.service.consul-${env}"
                slave="slave.mariadb-proxy-${db_cluster}-dba-proxies-db.service.consul-${env}"
            else
               host="master.mariadb-proxy-${db_cluster}-dba-proxies-db.service.consul"
               slave="slave.mariadb-proxy-${db_cluster}-dba-proxies-db.service.consul"
            fi

	    db="${migration#*__}"
            db="${db%%__*}"

            echo "deploying to ${host} ..."

            if [ -n "$user" ] && [ -n "$host" ] && [ -n "$P" ]; then
                if mysql -u"${user}" -p"${P}" -h"${host}" -e "use mysql;" 2>/dev/null; then
                    query="SHOW VARIABLES LIKE 'read_only';"
                    read_only_status=$(mysql -u${user} -p${P} -h${host} -e "$query" 2>/dev/null | grep -i 'read_only' | awk '{print $2}')
                    if [ "$read_only_status" == "OFF" ]; then

			infdba=$(basename "$(echo "$migration_file" | grep -o 'INFDBA[^/]*')")

	                # search migration file for ddl commands
			ddl_keywords=("create database" "create table" "alter table" "drop table" "rename table")
			ddlcmd=$(check_ddl_keywords "$migration_file" "${ddl_keywords[@]}" | xargs)
                        if grep -qi "alter table" "$migration_file"; then
                            read -p "Enter [yes] to run direct ALTER, or [no] to run with pt-osc (yes/no): " choice 
                            if [ "$choice" = "yes" ] || [ "$choice" = "y" ]; then
				update_mysql_access_cmd "$user" "$host" "$P" "$migration_file"
				mysql_login=$(mysql -u${user} -h ${host} -p${P} < $migration_file) || { echo "You have sql syntax error in your migration"; exit 1; }
                                query="INSERT INTO SCHEMA_CHANGELOG VALUES(null,'$infdba','$db','${user}','$txn_status','$ddlcmd','$migration',NOW());"
                                mysql -u${user} -h${host} -p${P} percona -e "${query}" || { echo "You have sql syntax error in your migration"; exit 1; }
                                echo "Schema change migration $migration has been deployed"
                                repeat_process
                            else
                                read -p "You have chosen to deploy with pt-osc, do you wish to continue? (yes/no): " choice 
                                if [ "$choice" = "yes" ] || [ "$choice" = "y" ]; then
                                    format_alter_stmts "$migration_file"
				    #awk '{$1=$1}1' $migration_file > ${migration_file}.tmp && mv ${migration_file}.tmp $migration_file
				    update_mysql_access_cmd "$user" "$host" "$P" "$migration_file"
                                    #read -p "Enter $env db Active Replica Reader hostname: " replica
		                    alter_stmt=$(get_ptosc_migration_info "${migration_file}")
                                    IFS='|' read -r table_name change_info <<< "$alter_stmt"
				    table_name=$(echo "${table_name//\`/}")

                                    pt-online-schema-change \
                                        -h ${host} \
                                        --user ${user} \
                                        --password ${P} \
                                        --max-load Threads_running=1500 \
                                        --critical-load Threads_running=1500 \
                                        --set-vars lock_wait_timeout=1 \
                                        --noversion-check \
                                        --noanalyze-before-swap \
                                        --no-drop-old-table \
                                        --alter "${change_info}" \
                                        --no-check-replication-filters \
                                        --recursion-method=dsn="h=${host},D=percona,t=dsns" \
                                        --max-lag 3s \
                                        --check-slave-lag h=${slave},P=3306 \
                                        D=${db},t=${table_name} --execute &&

                                    query="INSERT INTO SCHEMA_CHANGELOG VALUES(null,'$infdba','$db','${user}','$txn_status','$ddlcmd','$migration',NOW());"
				    update_mysql_access_cmd "$user" "$host" "$P" "$migration_file"
                                    mysql -u${user} -h${host} -p${P} percona -e "${query}" || { echo "You have sql syntax error in your migration"; exit 1; }
                                    #rm ${migration_file}.tmp
                                    repeat_process
                                else
                                    echo "You have chosen not to run the migration. Good bye!"
				    exit 1
                                fi
                            fi       
                        else
			    update_mysql_access_cmd "$user" "$host" "$P" "$migration_file"
                            mysql -u${user} -h ${host} -p${P} < "${migration_file}" || { echo "You have sql syntax error in your migration"; exit 1; }
                            query="INSERT INTO SCHEMA_CHANGELOG VALUES(null,'$infdba','$db','${user}','$txn_status','$ddlcmd','$migration',NOW());"
                            mysql -u${user} -h${host} -p${P} percona -e "${query}" || { echo "You have sql syntax error in your migration"; exit 1; }
                            echo "Schema change migration $migration has been deployed."
                            repeat_process
                        fi
			repeat_process
                    else
                        echo "The node is in read_only (RO) status, Migration cannot be performed."
                        echo "Make sure to run all migrations on the master node."
                        exit 1
                    fi
		else
                    echo "Failed to connect to MySQL. Please check if MySQL on ${host} is Running, or if password, host or database name is correct"
                    echo "Also make sure all other info is entered correctly such as version or migration"
                    repeat_process
                fi        
            else
                echo "make sure user, host, db and otherDB related info were entered correctly"
		repeat_process
            fi		    
        else
            echo "Make sure you picked the appropriate choice for the task you plan to carry out"
	    repeat_process
        fi		
    fi
}

start_self_guide_process
