#!/bin/bash

set -e

# ANSI escape codes for color
YELLOW=$'\e[93m'
BLACK=$'\e[1;33m'
RESET=$'\e[0m'

SOURCE=${BASH_SOURCE[0]}
while [ -L "$SOURCE" ]; do
  DIR=$( cd -P "$( dirname "$SOURCE" )" >/dev/null 2>&1 && pwd )
  SOURCE=$(readlink "$SOURCE")
  [[ $SOURCE != /* ]] && SOURCE=$DIR/$SOURCE
done
BASEDIR=$( cd -P "$( dirname "$SOURCE" )" >/dev/null 2>&1 && pwd )


# Change terminal text color to yellow if env is PROD
function terminal_env_colors() {
  db_env="$1"
  printf "${BLACK}"

  if [ "$db_env" == "prod" ]; then
      printf "${YELLOW}"
  else
      printf "${RESET}"
  fi
}

cmd_options=("create new migration" "list existing migrations" "edit existing migration" "view existing migration" "delete existing migration" "list pending migrations" "execute existing migration")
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
    DB=$4
    migfile=$5
    if grep -qi "create database" "$migfile"; then
        mysql_login=$(mysql -u${U} -h ${H} -p${P} < $migfile) || { echo "You have sql syntax error in your migration"; exit 1; }
        mysql -u${user} -p${P} -h${host} ${DB} < $BASEDIR/templates/schema_changelog.sql
        mysql -u${user} -p${P} -h${host} ${DB} < $BASEDIR/templates/ptc-dsn.sql
    else
        echo "Database: $DB"	    
        #mysql_login=$(mysql -u${U} -h ${H} -p${P} $DB < $migfile) || { echo "You have sql syntax error in your migration"; exit 1; }
        mysql -u${user} -p${P} -h${host} $DB < $BASEDIR/templates/schema_changelog.sql
        mysql -u${user} -p${P} -h${host} $DB < $BASEDIR/templates/ptc-dsn.sql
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
    local search_table=$2

    local table_name=$(grep -ioP "${search_table}\s+\K\w+" "$migration_file" | head -n 1)
    local alter_stmt=$(grep -oP "(?<=${table_name}).*" "$migration_file")

    echo "$table_name|$alter_stmt"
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

choose_environment

base_migrationsdir="$BASEDIR/migrations"
envdir="$base_migrationsdir/$env"

repeat_process(){
    echo -e "\n"	
    read -p "Do you want to perform another transaction? (yes/no): " choice
    if [ "$choice" = "yes" ] || [ "$choice" = "y" ]; then
        choose_environment
	start_self_guide_process
    else
        echo "Good bye"
        exit 0
    fi
}

get_infdba(){
    process_infdba_input
    infdbadir=$(find "$envdir" -type d -name "$infdba" 2>/dev/null)
    versiondir=$(basename "$infdbadir")
    if [ -n "$infdbadir" ]; then
        if [ -z "$(ls -A $infdbadir)" ]; then
            echo "No migrations found for $infdba"
	    exit 1
	else
            echo -e "Listing migration files for $infdba:\n"
            ls -1 "$infdbadir"
            #repeat_process
        fi
    else
        echo "Migration directory $infdba not found in $envdir."
        echo "Make sure the $infdba was previously created for $env, "
	#exit 1
    fi
}

update_schema_change(){
    local migration_file=$1
    if grep -qi "create database" "$migration_file"; then
        if grep -qi "create database if not exists" "$migration_file"; then
            break
        else
            sed -i 's/create database/create database if not exists/Ig' $migration_file
        fi
    fi

    if grep -qi "create table" "$migration_file"; then
        if grep -qi "create table if not exists" "$migration_file"; then
            break
        else
            sed -i 's/create table/create table if not exists/Ig' $migration_file
        fi
    fi

    if grep -qi "create index" "$migration_file"; then
        if grep -qi "create index if not exists" "$migration_file"; then
            break
        else
            sed -i 's/create index/create index if not exists/Ig' $migration_file
        fi
    fi

    if grep -qi "drop database" "$migration_file"; then
        if grep -qi "drop database if exists" "$migration_file"; then
            break
        else
            sed -i 's/drop database/drop database if exists/Ig' $migration_file
        fi
    fi

    if grep -qi "drop table" "$migration_file"; then
        if grep -qi "drop table if exists" "$migration_file"; then
            break
        else
            sed -i 's/drop table/drop table if exists/Ig' $migration_file
        fi
    fi

    if grep -qi "alter table" "$migration_file"; then
        if grep -qi "add column if not exists" "$migration_file"; then
            break
        else
            sed -i 's/add column/add column if not exists/Ig' $migration_file
        fi

        if grep -qi "drop column if exists" "$migration_file"; then
            break
        else
            sed -i 's/drop column/drop column if exists/Ig' $migration_file
       fi
    fi
}

start_self_guide_process() {
if [ "$env" == "uat" ] || [ "$env" == "prod" ]; then
    #terminal_env_colors "$env"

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
	    read -p "Enter DB Schema name. Schema always starts with <kraken_*> e.g. kraken_trade_test: " database

	    #table_info="${$table// /_}"
            infdbadir="$envdir/$namespace/$infdba"
	    mkdir -p $infdbadir
            migration_file=$now"__"$database"__"$ddl.sql
            touch $infdbadir/$migration_file &&
            echo "-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema" >> $infdbadir/$migration_file
            echo "-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough" >> $infdbadir/$migration_file
            vi $infdbadir/$migration_file &&
            update_schema_change "$infdbadir/$migration_file"
            echo "Migration has been created. $migration_file"
            echo -e "*COPY* the info below and add it in your MR & $infdba for the dba team to review and approve this migration:\n"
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
	    get_infdba	
            while true; do
	        read -p "Copy and enter the *.sql migration file to edit from the list above : " migration
	        migration_file=$(find "$envdir" -type f -name "$migration")
                if [ -n "$migration_file" ]; then
	            vi $migration_file
		    repeat_process	        	    
	        else
			echo "Migration file $migration not found. Make sure you entered the correct $env migration file from the list above."
                fi		
            done		
        elif [ "$cmd" == "view" ]; then
	    get_infdba	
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
        elif [ "$cmd" == "delete" ]; then
            echo -e "\n========================================================"
            echo " You can delete entire infdba version folder e.g., INFDBA-XXXX"
            echo " Or you can delete individual *.sql migration found in the MR"
            echo -e "==========================================================\n"
            
	    get_infdba	
	    while true; do
	        read -p "Enter INFDBA-XXXX to delete all the files listed above, or enter the *.sql from the list above to delete: " migration
	        migration_file=$(find "$envdir" -type f -name "$migration")
	        infdbadir=$(find "$envdir" -type d -name "$migration")

                if [ -n "$migration_file" ]; then
                    read -p "Are you sure you want to delete this migration file? (yes/no): " choice
                    if [ "$choice" = "yes" ] || [ "$choice" = "y" ]; then
                        rm $migration_file && 
                        echo "Migration file $migration has been deleted"
		        repeat_process
	            else
		        echo "Migration file $migration was not deleted. Delete Cancelled"
		        repeat_process
	            fi	     
                elif [ -n "$infdbadir" ]; then 
		    read -p "Are you sure you want to delete this migration folder? (yes/no): " choice
                    if [ "$choice" = "yes" ] || [ "$choice" = "y" ]; then
                        rm -rf $infdbadir &&
                        echo "Migration on folder $migration has been deleted:"
		        repeat_process
                    else
                        echo "INFDBA version folder $infdba was not deleted. Delete Cancelled"
		    fi   
                else
                    echo "Sorry, entered migration was not found in $env."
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

            if [ -n "$user" ] && [ -n "$host" ] && [ -n "$db" ] && [ -n "$P" ]; then
                if mysql -u"${user}" -p"${P}" -h"${host}" -e "use mysql;" 2>/dev/null; then
                    query="SHOW VARIABLES LIKE 'read_only';"
                    read_only_status=$(mysql -u${user} -p${P} -h${host} -e "$query" 2>/dev/null | grep -i 'read_only' | awk '{print $2}')
                    if [ "$read_only_status" == "OFF" ]; then
			migration_file=$(find "$envdir" -type f -name "$migration") 

	                # search migration file for ddl commands
			ddl_keywords=("create database" "create table" "alter table" "drop table" "rename table")
			ddlcmd=$(check_ddl_keywords "$migration_file" "${ddl_keywords[@]}" | xargs)
                        if grep -qi "alter table" "$migration_file"; then
                            read -p "You are about to execute using straight ALTER, do you want to continue? (yes/no): " choice 
                            if [ "$choice" = "yes" ] || [ "$choice" = "y" ]; then
				update_mysql_access_cmd "$user" "$host" "$P" "$db" "$migration_file"
				mysql_login=$(mysql -u${user} -h ${host} -p${P} $db < $migration_file) || { echo "You have sql syntax error in your migration"; exit 1; }
                                query="INSERT INTO SCHEMA_CHANGELOG VALUES(null,'$infdba','${user}','$txn_status','$ddlcmd','$migration',NOW());"
                                mysql -u${user} -h${host} -p${P} ${db} -e "${query}" || { echo "You have sql syntax error in your migration"; exit 1; }
                                echo "Schema change migration $migration has been deployed"
                                repeat_process
                            else
                                read -p "Do you want to deploy with pt-osc? (yes/no): " choice 
                                if [ "$choice" = "yes" ] || [ "$choice" = "y" ]; then
				    update_mysql_access_cmd "$user" "$host" "$P" "$db" "$migration_file"
                                    read -p "Enter $env db Active Replica Reader hostname: " replica
		                    alter_stmt=$(get_ptosc_migration_info "$migration_file" "alter table")
                                    IFS='|' read -r table_name change_info <<< "$alter_stmt"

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
                                        --check-slave-lag h=${replica},P=3306 \
                                        D=${db},t=${table_name} --execute &&

                                    query="INSERT INTO SCHEMA_CHANGELOG VALUES(null,'$infdba','${user}','$txn_status','$ddlcmd','$migration',NOW());"
				    update_mysql_access_cmd "$user" "$host" "$P" "$db" "$migration_file"
                                    mysql -u${user} -h${host} -p${P} ${db} -e "${query}" || { echo "You have sql syntax error in your migration"; exit 1; }
                                    echo "Schema change migration $migration has been deployed"
                                    repeat_process
                                else
                                    echo "You have chosen not to run the migration. Good bye!"
				    exit 1
                                fi
                            fi       
                        else
			    update_mysql_access_cmd "$user" "$host" "$P" "$db" "$migration_file"
                            mysql -u${user} -h ${host} -p${P} ${db} < $migration_file || { echo "You have sql syntax error in your migration"; exit 1; }
                            query="INSERT INTO SCHEMA_CHANGELOG VALUES(null,'$infdba','${user}','$txn_status','$ddlcmd','$migration',NOW());"
                            mysql -u${user} -h${host} -p${P} ${db} -e "${query}" || { echo "You have sql syntax error in your migration"; exit 1; }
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
                    exit 1
                fi        
            else
                echo "make sure user, host, db and otherDB related info were entered correctly"
		exit 1
            fi		    
        else
            echo "Make sure you picked the appropriate choice for the task you plan to carry out"
	    exit 1
        fi		
    fi
}

start_self_guide_process
