"""Optional advisory providers. No case data, tool calls, or write capability."""
from __future__ import annotations
import json
import os
import urllib.error
import urllib.request
from urllib.parse import urlsplit

TOPICS = {
    'amendment': ('Explain the generic steps for a fictional address amendment, including review and human approval.',
                  'Submit an amendment, review the base revision, obtain human approval and a separate write release.'),
    'finance': ('Explain why a fictional finance application should have case-scoped read access.',
                'Use case-scoped read permission; do not make payments or changes automatically.'),
    'key_loss': ('Explain generic fictional hardware-key loss handling without inventing recovery credentials.',
                 'Revoke the lost key and affected sessions; use a separately verified recovery procedure.'),
}

class ProviderError(RuntimeError):
    pass

class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        raise ProviderError('PROVIDER_REDIRECT_BLOCKED')

def post_json(url, payload, headers):
    # No proxy or redirects; never log payload or credentials.
    opener = urllib.request.build_opener(urllib.request.ProxyHandler({}), NoRedirect())
    request = urllib.request.Request(url, data=json.dumps(payload).encode(),
                                     headers={'Content-Type':'application/json', **headers}, method='POST')
    try:
        with opener.open(request, timeout=20) as response:
            data = response.read(500001)
            if len(data) > 500000:
                raise ProviderError('PROVIDER_RESPONSE_TOO_LARGE')
            value = json.loads(data)
            if not isinstance(value, dict):
                raise ProviderError('PROVIDER_RESPONSE_INVALID')
            return value
    except (OSError, ValueError, urllib.error.URLError):
        raise ProviderError('PROVIDER_UNAVAILABLE') from None

class Assistant:
    def __init__(self, mode='rules', *, model='', local_url='http://127.0.0.1:11434/v1',
                 allow_network=False, api_key='', local_key='', transport=post_json):
        if mode not in {'off','rules','local','openai'}:
            raise ValueError('UNKNOWN_PROVIDER')
        if mode in {'local','openai'} and (not allow_network or not model):
            raise ValueError('PROVIDER_EXPLICIT_OPT_IN_AND_MODEL_REQUIRED')
        if mode == 'openai' and not api_key:
            raise ValueError('OPENAI_API_KEY_REQUIRED')
        if mode == 'local':
            u = urlsplit(local_url)
            if (u.scheme != 'http' or u.hostname not in {'127.0.0.1','localhost','::1'} or
                u.username or u.password or u.query or u.fragment or u.path.rstrip('/') != '/v1' or not u.port):
                raise ValueError('LOCAL_PROVIDER_LOOPBACK_V1_REQUIRED')
            # Resolve localhost explicitly, avoiding arbitrary DNS resolution.
            host = '[::1]' if u.hostname == '::1' else '127.0.0.1'
            local_url = f'http://{host}:{u.port}/v1'
        self.mode, self.model, self.url = mode, model, local_url
        self._key, self._local_key, self._transport = api_key, local_key, transport

    @classmethod
    def from_env(cls):
        return cls(os.getenv('BS_AI_MODE','rules'), model=os.getenv('BS_AI_MODEL',''),
                   local_url=os.getenv('BS_LOCAL_AI_URL','http://127.0.0.1:11434/v1'),
                   allow_network=os.getenv('BS_AI_ALLOW_NETWORK')=='1',
                   api_key=os.getenv('OPENAI_API_KEY',''), local_key=os.getenv('BS_LOCAL_AI_KEY',''))

    def answer(self, topic):
        # Only a fixed generic educational prompt is sent. No arbitrary text,
        # identities, case metadata, notes, session tokens or DB records.
        if topic not in TOPICS:
            raise ValueError('UNKNOWN_ASSISTANT_TOPIC')
        prompt, rule = TOPICS[topic]
        if self.mode == 'off':
            raise ProviderError('ASSISTANT_DISABLED')
        if self.mode == 'rules':
            answer = rule
        elif self.mode == 'local':
            headers = {'Authorization':f'Bearer {self._local_key}'} if self._local_key else {}
            data = self._transport(self.url+'/chat/completions',
                {'model':self.model,'messages':[{'role':'user','content':prompt}],
                 'max_tokens':300,'stream':False}, headers)
            try: answer = data['choices'][0]['message']['content']
            except (KeyError, IndexError, TypeError): raise ProviderError('PROVIDER_RESPONSE_INVALID') from None
        else:
            data = self._transport('https://api.openai.com/v1/responses',
                {'model':self.model,'input':prompt,'store':False,'max_output_tokens':300},
                {'Authorization':f'Bearer {self._key}'})
            try:
                answer = '\n'.join(c['text'] for item in data['output'] if item.get('type')=='message'
                                   for c in item.get('content',[]) if c.get('type')=='output_text')
            except (KeyError, TypeError, AttributeError): raise ProviderError('PROVIDER_RESPONSE_INVALID') from None
        if not isinstance(answer,str) or not answer.strip():
            raise ProviderError('PROVIDER_RESPONSE_INVALID')
        return {'mode':self.mode,'advisory_text':answer[:8000],'canonical':False,
                'database_written':False,'data_scope':'fixed_generic_synthetic_topic_only'}
