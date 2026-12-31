"""Local and HTTP transports, sharing exactly the same application service."""
import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from .assistant import ProviderError

class LocalAdapter:
    def __init__(self, service, role, code):
        self.service=service
        self.token=service.login(role,code)['token']
    def call(self, action, **data):
        return self.service.act(self.token,action,data)

def make_server(service, port=0):
    class Handler(BaseHTTPRequestHandler):
        def log_message(self,*args): pass
        def respond(self,status,body,kind='application/json'):
            if kind=='application/json': body=json.dumps(body).encode()
            self.send_response(status)
            self.send_header('Content-Type',kind)
            self.send_header('Content-Length',str(len(body)))
            self.send_header('Cache-Control','no-store')
            self.send_header('X-Content-Type-Options','nosniff')
            self.send_header('Content-Security-Policy',"default-src 'none'; script-src 'self'; style-src 'self'; connect-src 'self'; base-uri 'none'; frame-ancestors 'none'; form-action 'none'")
            self.end_headers(); self.wfile.write(body)
        def local_origin(self):
            expected=f'127.0.0.1:{self.server.server_port}'
            return self.headers.get('Host')==expected and self.headers.get('Origin',f'http://{expected}')==f'http://{expected}'
        def do_GET(self):
            if not self.local_origin(): return self.respond(403,{'error':'ORIGIN_DENIED'})
            if self.path=='/health': return self.respond(200,{'status':'ok','synthetic':True})
            files={'/':('index.html','text/html; charset=utf-8'),'/app.js':('app.js','application/javascript'),'/style.css':('style.css','text/css')}
            if self.path in files:
                name,kind=files[self.path]
                return self.respond(200,(Path(__file__).resolve().parents[1]/'web'/name).read_bytes(),kind)
            self.respond(404,{'error':'NOT_FOUND'})
        def do_POST(self):
            if not self.local_origin(): return self.respond(403,{'error':'ORIGIN_DENIED'})
            if self.path not in {'/api/login','/api/action'}: return self.respond(404,{'error':'NOT_FOUND'})
            try:
                if self.headers.get_content_type()!='application/json': raise ValueError()
                length=int(self.headers.get('Content-Length','0'))
                if not 0<length<=65536: raise ValueError()
                data=json.loads(self.rfile.read(length))
                if not isinstance(data,dict): raise ValueError()
                if self.path=='/api/login':
                    if set(data)!={'role','code'} or not isinstance(data['role'],str): raise ValueError()
                    result=service.login(data['role'],data['code'])
                else:
                    if set(data)!={'action','data'} or not isinstance(data['action'],str): raise ValueError()
                    auth=self.headers.get('Authorization','')
                    if not auth.startswith('Bearer '): raise PermissionError()
                    result=service.act(auth[7:],data['action'],data['data'])
                self.respond(200,result)
            except ProviderError: self.respond(503,{'error':'PROVIDER_UNAVAILABLE_OR_DISABLED'})
            except PermissionError: self.respond(403,{'error':'DENIED'})
            except (ValueError,TypeError,KeyError): self.respond(400,{'error':'INVALID_REQUEST'})
            except Exception: self.respond(500,{'error':'INTERNAL_ERROR'})
    return ThreadingHTTPServer(('127.0.0.1',port),Handler)
