import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  vus: 10,
  duration: '20s',
  thresholds: {
    http_req_duration: ['p(95)<500'], // 95% < 500ms
    http_req_failed: ['rate<0.01'],   // error < 1%
  },
};

export default function () {
  const res = http.get('https://test-api.k6.io/public/crocodiles');
  check(res, {
    'status is 200': (r) => r.status === 200,
  });
  sleep(1);
}
