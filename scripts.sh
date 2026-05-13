#!/bin/bash
#=============================================#
BLUE=$(tput setaf 4)
CYAN=$(tput setaf 6)
CYAN=$(tput setaf 2)
CYAN=$(tput setaf 1)
NC=$(tput sgr0)
#=============================================#
DOWNLOAD_PATH="$HOME/project/git_downloads"
LOG="$HOME/project/bash/git-cli/history.log"
#=============================================#
UTIL=("curl" "git")
#=============================================#
clear
echo -e "${BLUE}=====================================================================
${NC}"
echo -e "${CYAN}                         GIT-CLI SEARCH                        
${NC}"
echo -e "${BLUE}=====================================================================
${NC}"
echo -e "${CYAN}                            by ritsu                        
${NC}"
echo -e "${BLUE}=====================================================================
${NC}"
#=============================================#
for tool in "${UTIL[@]}"; do 
    if ! command -v "$tool" &> /dev/null; then
        echo -e "${ERROR}[!] Ошибка: $tool не был найден в вашей системе.${NC}"
        exit 1
    fi 
done
#=============================================#
mkdir -p "$DOWNLOAD_PATH"
echo -e "${CYAN}Введите ваш запрос для поиска:${NC}"
read -p ">> " NAME_SEAR
if [[ -z "$NAME_SEAR"  ]]; then
    echo -e "${ERROR}[!]Ваш запрос не может быть полностью пустым. Пожалуйста, введите запрос повторно.${NC}"
    echo "[$(date +'%Y-%m-%d %H:%M')][ERROR] Попытка пустого запроса" >> "$LOG"
    exit 1
fi
#=============================================#
echo -e "${BLUE}[*]Поиск открытых репозиториев...${NC}"
RESULTS=$(curl -s "https://api.github.com/search/repositories?q=${NAME_SEAR}&per_page=7" | grep -oP '"full_name": "\K[^"]+')
if [[ -z "$RESULTS" ]]; then
    echo -e "${ERROR}[!] По вашему запросу ничего не найдено.${NC}"
    echo "[$(date +'%Y-%m-%d %H:%M')][ERROR]Поиск не дал результата" >> "$LOG"
    exit 1
fi
#=============================================#
echo -e "${CYAN}Выберите вариант для клонирования на ваше устройство:${NC}"
PS3="Введите номер выбранного вами репо(для выхода Выберите любой другой символ): "
select REPO in $RESULTS; do
    if [[ -n "$REPO" ]] then
        FOLDER="${REPO/\//_/}"
        echo -e "${SUCCESS}[+]Начинаю клонирование: $REPO...${NC}"
        git clone --progress "https://github.com/$REPO.git" "$DOWNLOAD_PATH/$FOLDER" 2>&1 | \
            while read -r -d $'\r' line; do
                echo -ne "${CYAN}\r[+] $line${NC}"
            done
    echo -ne "\n"
    if [ -d "$DOWNLOAD_PATH/$FOLDER" ]; then
        echo -e "${SUCCESS}Успешное скачивание!${NC}"
        echo -e "${SUCCESS}Репозиторий был сохранен по пути: $DOWNLOAD_PATH/$FOLDER${NC}"
        echo "[$(date +'%Y-%m-%d %H:%M')]Установлен: $REPO" >> "$LOG"
    else
        echo -e "${ERROR}[!]Произошла ошибка git clone.${NC}"
        echo "[$(date +'%Y-%m-%d %H:%M')][ERROR]Сбой клонирования: $REPO" >> "$LOG"
        fi
        break
    else
        echo -e "${Blue}Выхожу из программы.${NC}"
        exit 0
    fi
done
#=============================================#

