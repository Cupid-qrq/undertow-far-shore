extends RefCounted

# Files are local to the profile directory. Keep both the last confirmed
# version and a fully written replacement if the program stops mid-commit.
const HEADER="; UNDERTOW / 2 / "
const FINAL="; END OF LOG"
var restored=""
var legacy=false
var loaded_from=""


func unpack(path):
    if not FileAccess.file_exists(path):return null
    var file=FileAccess.open(path,FileAccess.READ)
    if file==null or file.get_length()>4194304:return null
    var text=file.get_as_text()
    file.close()
    if text.begins_with(HEADER):
        var end=text.find("\n")
        if end<0 or not text.ends_with(FINAL+"\n"):return null
        var checksum=text.substr(HEADER.length(),end-HEADER.length())
        text=text.substr(end+1)
        if text.sha256_text()!=checksum:return null
    elif not text.contains("[settings]") or not text.contains("[records]"):
        return null
    var cfg=ConfigFile.new()
    if cfg.parse(text)!=OK or not cfg.has_section("settings") or not cfg.has_section("records"):return null
    return cfg


func open(profile_path,old=""):
    restored=""
    loaded_from=""
    legacy=false
    var attempted=false
    for suffix in ["",".next",".bak"]:
        var path=profile_path+suffix
        if not FileAccess.file_exists(path):continue
        attempted=true
        var cfg=unpack(path)
        if cfg==null:continue
        loaded_from=path
        if suffix!="":restored="已从本地备份恢复航海日志"
        return cfg
    if old!="" and FileAccess.file_exists(old):
        var cfg=unpack(old)
        if cfg:
            loaded_from=old
            legacy=true
            restored="已读入七号站的设置与纪录"
            return cfg
    if attempted:restored="未能读取航海日志，原文件将单独保留"
    return null


func store(path,cfg):
    var content=cfg.encode_to_text()+FINAL+"\n"
    var raw=HEADER+content.sha256_text()+"\n"+content
    var base=ProjectSettings.globalize_path(path)
    var next=base+".next"
    var backup=base+".bak"
    # If recovery used an intact staging file, move it out of harm's way first.
    if loaded_from==path+".next" and unpack(next)!=null:
        var saved=DirAccess.rename_absolute(next,backup)
        if saved!=OK:return saved
        loaded_from=path+".bak"
    var file=FileAccess.open(next,FileAccess.WRITE)
    if file==null:return FileAccess.get_open_error()
    file.store_string(raw)
    file.flush()
    var result=file.get_error()
    file.close()
    if result!=OK:return result
    if unpack(next)==null:return ERR_FILE_CORRUPT
    var kept=""
    if FileAccess.file_exists(base):
        kept=backup if unpack(base)!=null else base+".unreadable-"+str(Time.get_unix_time_from_system())
        result=DirAccess.rename_absolute(base,kept)
        if result!=OK:return result
    result=DirAccess.rename_absolute(next,base)
    if result!=OK and kept!="":
        DirAccess.rename_absolute(kept,base)
    elif result==OK:
        loaded_from=path
        legacy=false
    return result
