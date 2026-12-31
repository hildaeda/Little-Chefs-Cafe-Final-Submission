"""Run with Blender's bundled Python or a Python installation with libsndfile.
The input files must be the matching downloaded Sound WAVs. There is no
synthesis, network access or change to source files. Existing exports stay put.
"""
from pathlib import Path
import os, sys, csv, ctypes as ct, ctypes.util, tempfile, shutil, wave, contextlib
from array import array
from math import isfinite
HERE=Path(__file__).resolve().parent
os.chdir(HERE)
def getlib():
    dirs=[Path(sys.executable).resolve().parent]
    for p in list(dirs[0].parents)[:4]:
        dirs.extend([p/'blender.shared',p/'lib',p/'Frameworks'])
    if sys.platform=='win32':
        dirs+=list((Path(os.getenv('ProgramFiles','C:/Program Files'))/'Blender Foundation').glob('Blender */blender.shared'))
    options=[d/f for d in dirs for f in ['sndfile.dll','libsndfile-1.dll','libsndfile.so.1','libsndfile.1.dylib'] if (d/f).is_file()]
    name=ctypes.util.find_library('sndfile')
    if name: options.append(name)
    for dll in options:
        try:return ct.CDLL(str(dll))
        except OSError:pass
    raise RuntimeError('libsndfile was not found. Use the Python included with Blender.'.replace('\u200b',''))
class SF(ct.Structure):
    _fields_=[('frames',ct.c_int64),('samplerate',ct.c_int),('channels',ct.c_int),('format',ct.c_int),('sections',ct.c_int),('seekable',ct.c_int)]
def encode(source,dest):
    dll=getlib()
    op=dll.sf_wchar_open if sys.platform=='win32' else dll.sf_open
    op.argtypes=[ct.c_wchar_p if sys.platform=='win32' else ct.c_char_p,ct.c_int,ct.POINTER(SF)]
    op.restype=ct.c_void_p
    dll.sf_close.argtypes=[ct.c_void_p]
    for f in (dll.sf_readf_float,dll.sf_writef_float):
        f.argtypes=[ct.c_void_p,ct.POINTER(ct.c_float),ct.c_int64];f.restype=ct.c_int64
    @contextlib.contextmanager
    def opened(p,mode,info):
        path=str(p.resolve()) if sys.platform=='win32' else os.fsencode(p.resolve())
        o=op(path,mode,ct.byref(info))
        if not o:raise RuntimeError('Cannot open '+p.name)
        try:yield o
        finally:
            if dll.sf_close(o):raise RuntimeError('Cannot finalize '+p.name)
    a=SF()
    with opened(source,16,a) as inf:
        if a.channels not in (1,2) or not 8000<=a.samplerate<=192000 or a.frames<=0:raise ValueError('Unexpected format')
        z=SF(0,a.samplerate,a.channels,0x200060,0,0)
        buf=(ct.c_float*(a.channels*4096))()
        with opened(dest,32,z) as out:
            while True:
                n=dll.sf_readf_float(inf,buf,4096)
                if n<=0:break
                if dll.sf_writef_float(out,buf,n)!=n:raise RuntimeError('Write failed')
    v=SF()
    with opened(dest,16,v) as test:
        if v.samplerate!=a.samplerate or v.channels!=a.channels or abs(a.frames-v.frames)>1 or v.format&65535!=96:raise RuntimeError('OGG verification failed')
def run():
    folder=HERE/'input';folder.mkdir(exist_ok=True)
    out=HERE/'export';out.mkdir(exist_ok=True)
    exported=0
    rows=list(csv.DictReader((HERE/'audio_map.csv').open(encoding='utf-8-sig')))
    for row in rows:
        f=folder/row['source_wav']
        dst=out/row['target']
        if not f.is_file():f=folder/(dst.stem+'.wav')
        if not f.is_file():print('Missing',row['source_wav']);continue
        if dst.exists():print('Kept',dst.name);continue
        try:
            with wave.open(str(f),'rb') as wav:
                duration=wav.getnframes()/wav.getframerate()
                if abs(duration-float(row['seconds']))>0.06:raise ValueError('Wrong duration')
                if wav.getsampwidth()!=2:raise ValueError('Use the original 16-bit WAV')
                pcm=wav.readframes(wav.getnframes())
                if not pcm or not any(pcm):raise ValueError('Empty or silent')
            with tempfile.TemporaryDirectory(dir=out) as td:
                tmp=Path(td)/dst.name
                if dst.suffix=='.ogg':encode(f,tmp)
                else:shutil.copyfile(f,tmp)
                with tmp.open('rb') as src,dst.open('xb') as dest:shutil.copyfileobj(src,dest)
            print('OK',dst.name);exported+=1
        except Exception as e:print('Check',f.name,str(e))
    print('New exports:',exported)
if __name__=='__main__':run()

