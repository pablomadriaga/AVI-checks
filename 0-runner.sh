#!/bin/bash

SCRIPT_DIR="./avi_scripts"
AVIS_FILE="avis.txt"
RESULTS_DIR="avi_resultados"
TOTAL_WIDTH=80
skip_avi=false

mkdir -p "$RESULTS_DIR"
rm -f "$RESULTS_DIR"/*.log

# Leer cada línea del archivo avis.txt
while IFS= read -r line || [ -n "$line" ]; do
  AVI_NAME=$(echo "$line" | awk '{print $1}')
  TOKEN=$(echo "$line" | awk '{print $2}')
  IP=$(echo "$line" | awk '{print $3}')

  REMAINING_WIDTH=$((TOTAL_WIDTH - 32 - ${#AVI_NAME}))
  printf "\e[38;5;214m===========Avi: %-*s%*s\e[0m\n" 32 "$AVI_NAME" $REMAINING_WIDTH "================================================================================="

  for script in "$SCRIPT_DIR"/*.sh; do
    if [[ -x "$script" ]]; then
      script_name=$(basename "$script")
      log_file="${RESULTS_DIR}/${script_name%.sh}.log"

      output=$("$script" "$AVI_NAME" "$TOKEN" "$IP")
      status=$?
      echo "======= ${AVI_NAME} ===================================================" >> "$log_file"
      echo "$output" >> "$log_file"

      echo "$output"

      if [[ "$script_name" == "1-check_connectivity.sh" && $status -ne 0 ]]; then
          echo -e "\e[38;5;202m>>>>> Falló test de conectividad. Saltando al próximo Avi\e[0m"
          skip_avi=true
          break
      fi

    else
      echo "Advertencia: $script no es ejecutable."
    fi
  done

  # Si falló test de conectividad, no seguimos con este Avi
  if $skip_avi; then
      continue
  fi

done < "$AVIS_FILE"

