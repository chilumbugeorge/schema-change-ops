#!/bin/bash

RED=$'\e[1;31m'
GREEN=$'\e[1;32m'
BLUE=$'\e[1;34m'
CYAN=$'\e[1;36m'
MAG=$'\e[1;35m'
NC=$'\e[0m'

ARG1=$1
ARG2=$2
ARG3=$3
ARG4=$4
ARG5=$5

#now=$(date +%Y%m%d%H%M%s%N | cut -b1-16)
now=$(date +%Y%m%d%H%M%S)
db_logs="scripts/schema_change_logs.sql"
db_info="defaults/$ARG1/db.json"
db_init="defaults/$ARG1/init.sql"
init_copy="templates/schema-init.sql"
init_verify="templates/schema-init-verify.sql"
migrations="migrations/$ARG1"
alter_template="templates/alter.json"
login_path=$ARG1
pt_cred="vault/.pt.cnf"
DDL_TB='SCHEMA_CHANGE_LOGS'

D=$(grep -Po '"'"database"'"\s*:\s*"\K([^"]*)' ${db_info})
H=$(grep -Po '"'"host"'"\s*:\s*"\K([^"]*)' ${db_info})

#U=$(my_print_defaults -s remote | grep user | cut -d "=" -f2)
#P=$(my_print_defaults -s remote | grep password | cut -d "=" -f2)
U=$(sed -n '1p' $pt_cred) 
P=$(sed -n '2p' $pt_cred)

ACCOUNT='vault/.my.cnf'
LOGIN="--defaults-file=${ACCOUNT}"

# Initialize DB credentials
if [[ "$ARG2" = "--auth" ]]; then
    if [ -z "$ARG3" ]; then
        echo "Make sure you enter an existing MySQL user"
        exit 1
    else
        mysql_config_editor set --login-path=${login_path} --host=$H --user=$ARG3 --password &&
        echo "MySQL user has been initialized"
        mysql_config_editor print --all
        exit 0
    fi
fi

if [[ "$ARG1" = "--help" ]]; then
    cat templates/manual
    exit 0
fi

mysql ${LOGIN} -h${H} $D < $db_logs

# Keep track of the latest migration version
db_version=$(mysql ${LOGIN} -h${H} -se "SELECT version FROM ${D}.${DDL_TB} ORDER BY version DESC LIMIT 1");
db_migration=$(mysql ${LOGIN} -h${H} -se "SELECT script FROM ${D}.${DDL_TB} where script='$ARG3'");


case "$ARG2" in
    "--version")
     if [ -z "$ARG3" ]; then	    
        migration_version="V__"$now
        mkdir $migrations/$migration_version
        echo "Migration version has been created: " ${BLUE}$migration_version${NC} 
    else	
        mkdir $migrations/$ARG3	
        echo "Migration version " ${BLUE}$ARG3${NC} "has been added"
    fi	
;;
   "--create")
     create=$(echo $ARG3 | grep -ioP create)
     alter=$(echo $ARG3 | grep -ioP alter)
     drop=$(echo $ARG3 | grep -ioP drop)

     json_script=$now"__"$ARG3.json
     sql_script=$now"__"$ARG3.sql

    case "$ARG4" in
    "-v")
	    
 if [[  -z "$ARG5" ]]; then
	 echo "Missing Version after -v e.g., -v V__20211020033722"
 else  	 
     if [[ ! -z "$create" ]]; then
         touch $migrations/$ARG5/$sql_script
         echo "migration $sql_script has been created"
     elif [[ ! -z "$alter" ]]; then
         cat $alter_template > $migrations/$ARG5/$json_script &&
         echo "migration $json_script has been created"
     elif [[ ! -z "$drop" ]]; then
         if [[ ! -z "$alter" ]]; then
             cat $alter_template > $migrations/$ARG5/$json_script &&
             echo "migration $json_script has been created"
         else
             touch $migrations/$ARG5/$sql_script
             echo "migration $sql_script has been created"
         fi
   
     else

        echo "Enter 1 to ALTER, or 2 to CREATE/DROP a Table"
        select yn in "Yes" "No"; do
        case $yn in
            Yes ) 
                #json_script=$version"__"$ARG3.json
                #db_migration=$(mysql --login-path=${login_path} -se "SELECT version FROM ${D}.${DDL_TB} where version='$now'");
                #if [ -z "$db_migration" ];then
                    cat $alter_template > $migrations/$ARG5/$json_script &&
                    echo "migration $json_script has been created"
               # else
                #    echo "migration already exists"
                #fi
            break;;
            No) 
                #sql_script=$version"__"$ARG3.sql
                #db_migration=$(mysql --login-path=${login_path} -se "SELECT version FROM ${D}.${DDL_TB} where version='$now'");
                #if [ -z "$db_migration" ];then
                    touch $migrations/$ARG5/$sql_script
                    echo "migration $sql_script has been created"
               # else
               #     echo "migration already exists"
               # fi
            break;;
        esac
        done
     fi   
     fi

     ;;
     *)
        echo "Make sure you enetered all arguments correctly in this format aylamig ads --create <migration-description> -v <version>"
	echo "E.g., aylamig ads --create alter_table_devices_add_column_oems -v V__20211020033722" 
        exit 1
       ;;
     esac 

    ;;
    "--info")
    if [[ "$ARG3" == "-v" ]]; then
        if [[ -z "$ARG4" ]]; then
	     echo "Missing Version after -v e.g., -v V__20211020033722"
        else
             migrations=$migrations/$ARG4
        fi	  
    elif [[ "$ARG3" == "head" ]]; then
        if [[ ! $ARG4 =~ ^[\-0-9]+$ ]]; then
            echo "Missing Integer value e.g., 5, to list the first 5 versions"
            exit 1
	else
            (ls -1t $migrations | head -$ARG4)
            exit 0
	fi
    elif [[ "$ARG3" == "tail" ]]; then
        if [[ ! $ARG4 =~ ^[\-0-9]+$ ]]; then
            echo "Missing Integer value e.g., 5, to list the last 5 versions"
            exit 1
	else
            (ls -1t $migrations | head -$ARG4)
            exit 0
	fi	   	
    elif [[  -z "$ARG3" ]]; then   
	(ls -l $migrations | awk '{print $9}')
        exit 0	
    else
	 echo "Seems you have entered wrong arguments"
         exit 1	 
    fi

    x=0
     while read line
     do
        #A1[ $x ]=$(echo $line | cut -d'_' -f1)
	A1[ $x ]=$(echo $line)
     (( x++ ))
     done < <(ls $migrations | tr '\n' '\n')

     i=0
    mapfile result < <(mysql ${LOGIN} -h${H} -se "SELECT script FROM ${D}.$DDL_TB")
    while IFS=$'\t' read version
    do
        A2[ $i ]=$version
    (( i++ ))
    done  < <(mysql ${LOGIN} -h${H} -se "SELECT script FROM ${D}.$DDL_TB")

    A3=()
    for j in "${A1[@]}"; do
        skip=
        for k in "${A2[@]}"; do
            [[ $j == $k ]] && { skip=1; break; }
        done
        [[ -n $skip ]] || A3+=("$j")
    done

     # Display file names
     for z in "${A3[@]}"
     do
          pending=$(ls $migrations | tr '\n' '\n' | grep $z)
          echo "${RED} Pending: ${NC}" $pending
     done
    ;;

    "--list")
 
    if [[ "$ARG3" == "-v" ]]; then
        if [[ -z "$ARG4" ]]; then
	     echo "Missing Version after -v e.g., -v V__20211020033722"
        else
             migrations=$migrations/$ARG4
        fi	  
    elif [[ "$ARG3" == "head" ]]; then
        if [[ ! $ARG4 =~ ^[\-0-9]+$ ]]; then
            echo "Missing Integer value e.g., 5, to list the first 5 versions"
            exit 1
	else
            (ls -1t $migrations | head -$ARG4)
            exit 0
	fi
    elif [[ "$ARG3" == "tail" ]]; then
        if [[ ! $ARG4 =~ ^[\-0-9]+$ ]]; then
            echo "Missing Integer value e.g., 5, to list the last 5 versions"
            exit 1
	else
            (ls -1t $migrations | head -$ARG4)
            exit 0
	fi	   	
    elif [[  -z "$ARG3" ]]; then   
	(ls -l $migrations | awk '{print $9}')
        exit 0	
    else
	 echo "Seems you have entered wrong arguments"
         exit 1	 
    fi

    x=0
     while read line
     do
        A1[ $x ]=$(echo $line)
     (( x++ ))
     done < <(ls $migrations | tr '\n' '\n')

     i=0
    mapfile result < <(mysql ${LOGIN} -h${H} -se "SELECT script FROM ${D}.$DDL_TB")
    while IFS=$'\t' read version
    do
        A2[ $i ]=$version
    (( i++ ))
    done  < <(mysql ${LOGIN} -h${H} -se "SELECT script FROM ${D}.$DDL_TB")

    A3=()
    for j in "${A1[@]}"; do
        skip=
        for k in "${A2[@]}"; do
            [[ $j == $k ]] && { skip=1; break; }
        done
        [[ -n $skip ]] || A3+=("$j")
    done

     # Display file names
     for z in "${A3[@]}"
     do
          pending=$(ls $migrations | tr '\n' '\n' | grep $z)
          echo "${RED} Pending: ${NC}" $pending
     done

     A4=()
     for j in "${A1[@]}"; do
        skip=
        for k in "${A3[@]}"; do
            [[ $j == $k ]] && { skip=1; break; }
        done
        [[ -n $skip ]] || A4+=("$j")
     done

     # Display executed migrations
     for y in "${A4[@]}"
     do
          printf "${BLUE}Migrated: ${NC}"
          (ls $migrations | tr '\n' '\n' | grep $y)
     done

    ;;
    "--init") tables=$(grep -ioP "(?<=exists )[^ ]+" templates/schema-init-verify.sql | tr -d \(); 
        sed '23r defaults/'"$ARG1"'/init.sql' defaults/$ARG1/schema-init.sql > defaults/$ARG1/schema-init-verify.sql
        mysql ${LOGIN} -h${H} $D < defaults/$ARG1/schema-init-verify.sql
        if [[ $? != 0 ]]; then
            exit 1
        else
            mysql ${LOGIN} -h${H} $D < $db_init
            printf "The schemas below have successfully been initialized:\n${MAG}${tables}${NC}\n"
        fi
    ;;
    "--migrate") 
	    
    if [[  "$ARG4" == "-v" ]]; then
      if [[  -z "$ARG5" ]]; then
	 echo "Missing Version after -v e.g., -v V__20211020033722"
      else
         migrations=$migrations/$ARG5

        if [[ "$ARG3" = $3 ]]; then
            read -r -p "Are You Sure About Running Migration ${MAG}$ARG3${NC}[Y/n] " input 
            case $input in
                [yY][eE][sS]|[yY]) echo "Yes"
                 ;;
                [nN][oO]|[nN]) echo "No"
                    exit 1
                ;;
                *)
                    echo "Invalid input..."
                   exit 1
                ;;
            esac

        #OV=$(echo $ARG3 | cut -d'_' -f1)
        OV=$ARG5
        printf "\n"
        ext="${ARG3##*.}"

        case "$ext" in
            "json") 
                T=$(jq -r '.table' $migrations/$ARG3)
                S=$(jq -r '.change' $migrations/$ARG3)
                pt-online-schema-change --charset utf8 --user ${U} --pass ${P} --alter "${S}" --host ${H} --recursion-method=none D=${D},t=${T} --execute &&
                mysql ${LOGIN} -h${H} -e "INSERT INTO ${D}.${DDL_TB} VALUES(null,'$OV','$U','$T','ALTER TABLE','$ARG3',NOW())";
                exit 0
            ;;
            "sql")             
                C=$(mysql ${LOGIN} -h${H} ${D} < $migrations/$ARG3);
                if [[ $? != 0 ]]; then
                    exit 1
                else
                    create=$(grep -ioP "(?<=create table )[^ ]+" $migrations/$ARG3 | tr -d \( | tr '\n' ' ');
                    drop=$(grep -ioP "(?<=drop table )[^ ]+" $migrations/$ARG3 | tr -d \();
                    update=$(grep -ioP "(?<=update )[^ ]+" $migrations/$ARG3 | tr -d \();
                    insert=$(grep -ioP "(?<=insert into )[^ ]+" $migrations/$ARG3 | tr -d \();
                    if [ ! -z "$create" ];then
                        echo $OV
                        mysql ${LOGIN} -h${H} -e "INSERT INTO ${D}.${DDL_TB} VALUES(null,'$OV','$U','${create}','CREATE TABLE','$ARG3',NOW())";
                        echo "Created Tables:" ${CYAN}$create${NC}
                        echo "Migration ${MAG}$ARG3${NC} was executed successfully"
                        exit 0
                    elif [ ! -z "$drop" ];then
                        mysql ${LOGIN} -h${H} -e "INSERT INTO ${D}.${DDL_TB} VALUES(null,'$OV','$U','${drop//;}','DROP TABLE','$ARG3',NOW())";
                        echo "Dropped Tables ${CYAN}$drop${NC}"
                        echo "Migration ${MAG}$ARG3${NC} was executed successfully"
                        exit 0
                    elif [ ! -z "$update" ];then
                        mysql ${LOGIN} -h${H} -e "INSERT INTO ${D}.${DDL_TB} VALUES(null,'$OV','$U','${update//;}','UPDATE TABLE','$ARG3',NOW())";
                        echo "Updated Tables ${CYAN}$update${NC}"
                        echo "Migration ${MAG}$ARG3${NC} was executed successfully"
                        exit 0
                    elif [ ! -z "$insert" ];then
                        mysql ${LOGIN} -h${H} -e "INSERT INTO ${D}.${DDL_TB} VALUES(null,'$OV','$U','${insert//;}','RECORD INSERTS','$ARG3',NOW())";
                        echo "Performed writes into Table  ${CYAN}$insert${NC}"
                        echo "Migration ${MAG}$ARG3${NC} was executed successfully"
                        exit 0
                    else
                        echo "This DDL or DML operation cannot be performed. Check to ensure its supported"			    
                    fi
                fi
                ;;
                *)
                echo "Check to ensure the DB argument is entered correctly" 
                exit 1
                ;;
            esac
            echo "Either the migration file is missing as an argument, or the file extension is wrong. Please check"
            exit 1
         fi

      fi
   else
       echo "Wrong arguments. Should be aylam <service> --migrate <migration-name> -v <version>"
       echo "E.g., aylam ads --migrate 20211020043237__alter_table_f_devices_add_column_oems.json -v V__20211020033722"
   fi       
   ;;
"--rollback") 

    if [[  "$ARG4" == "-v" ]]; then
      if [[  -z "$ARG5" ]]; then
	 echo "Missing Version after -v e.g., -v V__20211020033722"
      else
         migrations=$migrations/$ARG5

        if [[ "$ARG3" = $3 ]]; then
            read -r -p "Are You Sure About Rolling Back ${MAG}$ARG3${NC}[Y/n] " input 
            case $input in
                [yY][eE][sS]|[yY]) echo "Yes"
                 ;;
                [nN][oO]|[nN]) echo "No"
                    exit 1
                ;;
                *)
                    echo "Invalid input..."
                   exit 1
                ;;
            esac
        OV=$(echo $ARG3 | cut -d'_' -f1)
        printf "\n"
        ext="${ARG3##*.}"
       fi	

        case "$ext" in
            "json") 
                T=$(jq -r '.table' $migrations/$ARG3)
                S=$(jq -r '.change' $migrations/$ARG3)
                col='add column'
                idx='add index'
                if grep -i "$col" "$migrations/$ARG3"; then
                    addcol=$(grep -ioP "(?<=add column )[^ ]+" $migrations/$ARG3 | tr -d \( | tr '\n' ' ');
                    IFS=' ' read -r -a array <<< "$addcol"
                    if [ -z "$db_migration" ];then
                        echo "Cannot rollback migration $ARG3. Make sure it was previously executed successfully" 
                        exit 1
                    else
                        #mysql --login-path=${login_path} -e "DELETE FROM ${D}.${DDL_TB} WHERE script='$db_migration'"
                        for columns in "${array[@]}"
                        do
                            pt-online-schema-change --charset utf8 --user ${U} --pass ${P} --alter "DROP COLUMN $columns" --host ${H} --recursion-method=none D=${D},t=${T} --execute &&
                            mysql ${LOGIN} -h${H} -e "DELETE FROM ${D}.${DDL_TB} WHERE version='$ARG5' AND script='$db_migration'"
                            echo "DROPPED column $columns"
                        done
                    fi
                elif grep -q "$idx" "$migrations/$ARG3"; then
                    idxcol=$(grep -ioP "(?<=add index )[^ ]+" $migrations/$ARG3 | cut -d \( -f 1 | tr -d \( | tr '\n' ' ');
                    IFS=' ' read -r -a array <<< "$idxcol"
                    if [ -z "$db_migration" ];then
                        echo "Cannot rollback migration $ARG3. Make sure it was previously executed successfully" 
                        exit 1
                    else
                    #mysql --login-path=${login_path} -e "DELETE FROM ${D}.${DDL_TB} WHERE script='$db_migration'"
                    for columns in "${array[@]}"
                    do
                        pt-online-schema-change --charset utf8 --user ${U} --pass ${P} --alter "DROP INDEX $columns" --host ${H} --recursion-method=none D=${D},t=${T} --execute &&
                        mysql ${LOGIN} -h${H} -e "DELETE FROM ${D}.${DDL_TB} WHERE version='$ARG5' AND script='$db_migration'"
                        echo "DROPPED column $columns"
                    done
                    fi
                else 
                    echo "Rollback of migration $ARG3  is not allowed"
                fi
            ;;
            "sql")             
                create=$(grep -ioP "(?<=create table )[^ ]+" $migrations/$ARG3 | tr -d \( | tr '\n' ' ');
                IFS=' ' read -r -a array <<< "$create"
                if [ -z "$db_migration" ];then
                    echo "Cannot rollback migration $ARG3. Make sure it was previously executed successfully" 
                    exit 1
                else
                mysql ${LOGIN} -h${H} -e "DELETE FROM ${D}.${DDL_TB} WHERE version='$ARG5' AND script='$db_migration'"
                for tables in "${array[@]}"
                do
                    mysql ${LOGIN} -h${H} -e "DROP TABLE ${D}.$tables"
                    echo "DROPPED TABLE $tables"
                done
                fi
                ;;
                *)
                echo "Check to ensure the DB argument is entered correctly" 
                exit 1
                ;;
            esac
            exit 1
       fi	
     fi  
   ;;

*)  
   echo "Check to ensure all parameter arguments were entered correctly" 
   exit 1
   ;; 
esac
