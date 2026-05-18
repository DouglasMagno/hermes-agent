import http from 'k6/http';
import { check } from 'k6';

// F3-B-7: 100 req/s durante 30s, p99 < 30s
export const options = {
  vus: 100,           // 100 usuários virtuais simultâneos
  duration: '30s',    // duração total 30 segundos
  thresholds: {
    http_req_duration: ['p(99)<30000'], // p99 < 30.000 ms (30s)
    http_req_failed: ['rate<0.01'],     // taxa de erro < 1%
  },
};

const BASE_URL = __ENV.HERMES_BASE_URL || 'http://localhost:8000';

export default function () {
  const res = http.get(`${BASE_URL}/health`);
  check(res, {
    'status is 200': (r) => r.status === 200,
    'response time < 30s': (r) => r.timings.duration < 30000,
  });
}
