import http from 'k6/http';
import { check } from 'k6';

const url = (__ENV.DEMO_URL || '').trim().replace(/\/$/, '');
const awsDemo = /^http:\/\/hotel-cias-[0-9]+\.ap-southeast-2\.elb\.amazonaws\.com$/;
if (!awsDemo.test(url)) {
  throw new Error('Set DEMO_URL to the HTTP load balancer address printed by Start AWS Hotel Demo.');
}

const peakRate = Number(__ENV.PEAK_RPS || 40);
if (!Number.isInteger(peakRate) || peakRate < 10 || peakRate > 100) {
  throw new Error('PEAK_RPS must be a whole number from 10 to 100.');
}

export const options = {
  scenarios: {
    hotel_demo: {
      executor: 'ramping-arrival-rate',
      startRate: 5,
      timeUnit: '1s',
      preAllocatedVUs: 10,
      maxVUs: 30,
      stages: [
        { target: 5, duration: '30s' },
        { target: peakRate, duration: '1m' },
        { target: peakRate, duration: '6m' },
        { target: 0, duration: '1m' },
      ],
      gracefulStop: '10s',
    },
  },
};

export default function () {
  const response = http.get(url + '/deployment/health', {
    redirects: 0,
    timeout: '5s',
    tags: { name: 'Hotel deployment health' },
  });
  check(response, { 'hotel health returned HTTP 200': (result) => result.status === 200 });
}
