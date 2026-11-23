function bundleid --wraps='mdls -name kMDItemCFBundleIdentifier' --description 'alias bundleid=mdls -name kMDItemCFBundleIdentifier'
    mdls -name kMDItemCFBundleIdentifier $argv
end
