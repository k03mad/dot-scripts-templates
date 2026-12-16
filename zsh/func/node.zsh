alias npmls="\
    echo \
    && echo ✨ \${c[green]}npm ls\${c[reset]} \
    && echo \
    && npm ls -g --depth=0 \
    && (npm outdated -g || true) \
"
alias npmcl="\
    echo \
    && echo ✨ npm rm \
    && echo \
    && (npm ls -g --json \
        | jq -r '.dependencies|keys-[\"npm\"]|join(\"\n\")' \
        | xargs -t npm remove -g || true) \
"

alias nvmin="nvm install \$(cat .nvmrc) && echo && npmin"
alias nvmup="nvm install node && echo && npmin"
alias nvmcl="rm -rfv \$(ls -td \${NVM_DIR}/versions/node/* | tail -n +2) && rm -rfv \${NVM_DIR}/.cache/bin"
alias nvmls="\
    echo \
    && echo \"✨ \${c[green]}npm  \${c[blue]}current\${c[reset]} v\$(npm -v)\" \
    && echo \
    && echo ✨ \${c[green]}node \${c[blue]}current\${c[reset]} \$(node -v) \
    && echo \"✨ \${c[green]}node \${c[magenta]}remote\${c[reset]}  \$(nvm version-remote)\" \
    && echo \
    && nvm ls
"

npmin() {
    local npmTools=(
        "@k03mad/dice"
        "@k03mad/dns-leak"
        "@k03mad/ip2geo"
        "@k03mad/nodejs-versions"
        "@playwright/cli:skip_termux"
        "ketch-cli:skip_termux"
        "npm-check-updates"
        "npm-check"
    )

    [[ -n ${TERMUX_VERSION} ]] && npmTools=(${npmTools:#*:skip_termux})
    npmTools=(${npmTools%:skip_termux})

    npm i "${npmTools[@]}" -g --dangerously-allow-all-scripts
    npm ls -g --depth=0
}

npmup() {
    npmls

    echo
    echo -e "\n✨ ${c[green]}npm update${c[reset]}\n"
    echo

    OUTDATED=$(npm outdated -g --parseable --depth=0)

    NPM_FROM=($(echo "$OUTDATED" | cut -d: -f3))
    NPM_FROM=(${NPM_FROM[@]/#npm@*})
    NPM_FROM=(${NPM_FROM[@]/#corepack@*})

    NPM_TO=($(echo "$OUTDATED" | cut -d: -f4))
    NPM_TO=(${NPM_TO[@]/#npm@*})
    NPM_TO=(${NPM_TO[@]/#corepack@*})

    for (( i = 1; i <= $#NPM_FROM; i++ )) do
        echo "✨ ${c[yellow]}${NPM_FROM[i]}${c[reset]} => ${c[green]}${NPM_TO[i]}${c[reset]}"
    done

    if (( ${#NPM_TO[@]} != 0 )); then
        npm i "${NPM_TO[@]}" -g --dangerously-allow-all-scripts
    fi
}
