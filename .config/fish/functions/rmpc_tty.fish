function rmpc_tty
        set -l RMPC_CONFIG_PATH "$HOME/.config/rmpc"
        set -l RMPC_CONFIG_FILENAME 'config_tty.ron'
    
        echo '// AUTO GENERATED CONFIG FILE, DO NOT CHANGE!!!' >"$RMPC_CONFIG_PATH/$RMPC_CONFIG_FILENAME"
        sed 's/\(^\s\+\?\)theme:.*/\1theme: "tty",/' "$RMPC_CONFIG_PATH/config.ron" >>"$RMPC_CONFIG_PATH/$RMPC_CONFIG_FILENAME"
        command rmpc --config "$RMPC_CONFIG_PATH/$RMPC_CONFIG_FILENAME" $argv
end
