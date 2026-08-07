function fish_prompt
    if not set -q VIRTUAL_ENV_DISABLE_PROMPT
        set -g VIRTUAL_ENV_DISABLE_PROMPT true
    end

    set -g __fish_git_prompt_showdirtystate true
    set -g __fish_git_prompt_showcolorhints true
    set -g __fish_git_prompt_showuntrackedfiles true

    set_color $fish_color_cwd
    printf '%s' (prompt_pwd)
    set_color --reset

    set -l k8s_ctx (kubectl config current-context 2>/dev/null)
    if test -n "$k8s_ctx"
        set_color cyan
        printf ' [k8s:%s]' $k8s_ctx
        set_color --reset
    end

    set -l gcp_account ""
    set -l gcloud_config_dir ~/.config/gcloud
    if test -n "$CLOUDSDK_CONFIG"
        set gcloud_config_dir $CLOUDSDK_CONFIG
    end
    set -l gcloud_active_config_file $gcloud_config_dir/active_config
    if test -f $gcloud_active_config_file
        set -l gcloud_config_file $gcloud_config_dir/configurations/config_(cat $gcloud_active_config_file)
        if test -f $gcloud_config_file
            set -l line (string match -r '^account = (.*)$' -- (cat $gcloud_config_file))
            if test (count $line) -ge 2
                set gcp_account $line[2]
            end
        end
    end
    if test -n "$gcp_account"
        set_color yellow
        printf ' [gcp:%s]' (string split '@' -- $gcp_account)[1]
        set_color --reset
    end

    set -l git_info (fish_git_prompt ' %s')
    if test -n "$git_info"
        printf '%s' $git_info
    end

    if test -n "$VIRTUAL_ENV"
        printf ' (%s)' (path basename $VIRTUAL_ENV)
    end

    printf '\n↪ '
    set_color --reset
end
