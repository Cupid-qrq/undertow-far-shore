"""Smoke-test the packaged menu without a QA bot or a player save."""
from array import array
from hashlib import file_digest
import argparse
import ctypes
from ctypes import wintypes
import json
import math
import re
import struct
import subprocess
import time
from pathlib import Path

from film import ROOT, ff, HIDDEN

QA = ROOT/'qa/shore'
OUT = QA/'boot'


def sha(file):
    with file.open('rb') as f:
        return file_digest(f,'sha256').hexdigest()


def close_menu(pid,seen):
    """Deliver a normal close request only to the window created by this test."""
    user=ctypes.WinDLL('user32',use_last_error=True)
    callback=ctypes.WINFUNCTYPE(wintypes.BOOL,wintypes.HWND,wintypes.LPARAM)
    user.GetWindowThreadProcessId.argtypes=[wintypes.HWND,ctypes.POINTER(wintypes.DWORD)]
    user.GetWindowTextW.argtypes=[wintypes.HWND,wintypes.LPWSTR,ctypes.c_int]
    user.PostMessageW.argtypes=[wintypes.HWND,wintypes.UINT,wintypes.WPARAM,wintypes.LPARAM]
    sent=[]
    @callback
    def pick(hwnd,_):
        owner=wintypes.DWORD()
        user.GetWindowThreadProcessId(hwnd,ctypes.byref(owner))
        if owner.value==pid:
            title=ctypes.create_unicode_buffer(192)
            user.GetWindowTextW(hwnd,title,len(title))
            if title.value not in seen:
                print('Test window:',repr(title.value),flush=True)
                seen.add(title.value)
            if 'UNDERTOW' in title.value.upper() or '逆潮' in title.value:
                if user.PostMessageW(hwnd,0x0010,0,0):  # WM_CLOSE
                    sent.append(title.value)
                    return False
        return True
    user.EnumWindows(pick,0)
    return bool(sent)


def recorded(path):
    if not path.is_file():return 0
    try:
        with path.open('rb') as stream:
            start=stream.read(1048576).find(b'movi')
            if start<0:return 0
            stream.seek(start+4)
            count=0
            while True:
                data=stream.read(8)
                if len(data)!=8:return count
                tag,length=struct.unpack('<4sI',data)
                if tag==b'00db':count+=1
                stream.seek(length+(length&1),1)
    except PermissionError:
        return 0


def check(app):
    OUT.mkdir(exist_ok=True,parents=True)
    take = str(time.time_ns())
    avi = OUT/(take+'.avi')
    log = OUT/(take+'.log')
    # Guest only disables loading and saving the profile. The engine receives
    # no game-specific camera, scenario, test input or debug commands.
    args = [app,'--log-file',log,'--position','-3300,12','--resolution','1920x1080',
            '--windowed','--write-movie',avi,'--fixed-fps','60','--quit-after','1200',
            '--','windowed','guest']
    launch=subprocess.STARTUPINFO()
    launch.dwFlags|=subprocess.STARTF_USESHOWWINDOW
    launch.wShowWindow=subprocess.SW_HIDE
    with subprocess.Popen(list(map(str,args)),cwd=app.parent,creationflags=HIDDEN,startupinfo=launch) as proc:
        start=time.monotonic()
        requested=False
        seen=set()
        while proc.poll() is None and time.monotonic()-start<130:
            if recorded(avi)>=300 and close_menu(proc.pid,seen):
                requested=True
                break
            time.sleep(.125)
        rc=proc.wait(timeout=30)
        assert rc==0 and requested,(rc,requested)
    text=log.read_text(encoding='utf8',errors='replace')
    errors=re.findall('^.*(?:ERROR:|WARNING:|FATAL|CRASH|SCRIPT ERROR).*$',text,re.M)
    assert not errors,errors
    device=re.search('^Vulkan .*Using Device .*$',text,re.M)
    assert device,text[-420:]
    nframes=ff('-i',avi,'-an','-vf','scale=64:36','-pix_fmt','gray','-f','rawvideo','pipe:1',
               stdout=subprocess.PIPE).stdout
    stride=64*36
    assert len(nframes)%stride==0 and len(nframes)//stride>=295
    last=nframes[-stride:]
    assert max(last)-min(last)>128 and len(set(last))>65
    pcm=ff('-i',avi,'-vn','-ac','1','-ar','16000','-f','f32le','pipe:1',stdout=subprocess.PIPE).stdout
    samples=array('f',pcm)
    rms=math.sqrt(sum(x*x for x in samples)/len(samples))
    assert len(samples)>4.8*16000 and .0001<rms<1.
    still=OUT/'menu.png'
    ff('-ss','4.73','-i',avi,'-frames:v','1',still)
    result=dict(binary=sha(app),pack=sha(app.with_suffix('.pck')),engine=device[0],flags=args[-2:],exit='WM_CLOSE',
                frames=len(nframes)//stride,audio_rms=round(rms,7),frame_sha256=sha(still),errors=errors)
    (QA/'metrics').mkdir(exist_ok=True)
    (QA/'metrics/firstboot.json').write_text(json.dumps(result,indent=2)+'\n',encoding='utf8')
    print(json.dumps(result,indent=2))


if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('--app',type=Path,default=ROOT/'build/windows/UNDERTOW.exe')
    check(p.parse_args().app.resolve(strict=True))
