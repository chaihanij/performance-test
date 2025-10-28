# Performance Testing

## Performance Testing คืออะไร?

การจำลองจำนวนผู้ใช้ หรือจำนวน Request ที่เกิดขึ้นจริง เพื่อวัด ความสามารถในการรองรับโหลดของระบบ เช่น การทดสอบว่า ระบบสามารถรองรับผู้ใช้พร้อมกัน 1000 คนได้หรือไม่ หรือ ระบบสามารถตอบสนองคำขอภายใน 2 วินาทีได้หรือไม่

## เครื่องมือสำหรับ Performance Testing

มีเครื่องมือหลายประเภทที่ใช้ในการทำ Performance Testing เช่น:

- Apache JMeter
- Gatling
- LoadRunner
- k6
- Locust
- Artillery

## ประเภทของ Performance Testing

| ประเภท              | คำอธิบาย                                  | ใช้เมื่อ         |
| ------------------- | -------------------------------------   | ---------------- |
| **Load Test**       | วัดประสิทธิภาพภายใต้โหลดปกติ/คาดการณ์         | ก่อน Release     |
| **Stress Test**     | ทรมานระบบจน “พัง” เพื่อรู้ขีดจำกัด              | ตรวจจุดอ่อน      |
| **Spike Test**      | โหลดขึ้นแบบพุ่งกระทันหัน                      | แคมเปญ/โปรโมชั่น |
| **Soak Test**       | ยิงยาว 8–24 ชั่วโมง                            | ตรวจ memory leak |
| **Breakpoint Test** | เพิ่มโหลดทีละขั้น จนระบบรับไม่ไหว              | หาจุดอิ่มตัว     |


### ตัวอย่างเข้าใจง่าย

| Test       | Scenario ตัวอย่าง                                        |
| ---------- | -------------------------------------------------------- |
| Load       | 200 users ใช้พร้อมกัน 30 นาที                            |
| Stress     | เพิ่ม users จาก 200 → 300 → 500 → ระบบล้ม                |
| Spike      | จาก 0 → 500 users ภายใน 1 วินาที                         |
| Soak       | ยิงเบา ๆ 100 users นาน 12 ชั่วโมง                        |
| Breakpoint | หา limit ว่าระบบรองรับได้เท่าไร เช่น 380 users คือจุดพัง |

### Metrics ที่ต้องรู้

| Metric                       | ความหมาย                                      | ควรสนใจเพราะ                  |
| ---------------------------- | --------------------------------------------- | ----------------------------- |
| **RPS (Request per Second)** | จำนวน request ต่อวินาที                       | บอก capacity จริง             |
| **Latency / Response Time**  | ใช้เวลาตอบสนองแค่ไหน                          | ผู้ใช้เป็นคนรอ ❗              |
| **Error Rate**               | % Request ล้มเหลว                             | SLA / คุณภาพ                  |
| **Percentile (p95/p99)**     | 95% หรือ 99% ของผู้ใช้ ทำงานเสร็จในเวลาเท่าไร | หาจุดเจ็บของผู้ใช้กลุ่ม "ช้า" |


ทำไมต้องดู p95 มากกว่า Average?

เพราะ ลูกค้าที่เจ็บที่สุด ทำให้เราสูญเสียมากที่สุด

Metric	ค่า
Avg	300 ms ✅
p95	1.5 sec 🔴
p99	5 sec 🔥 จุดบั๊ก

Average หลอกตา
Percentile บอกความจริง

📌 QA ที่ดีต้องดู p95/p99 + Error Rate เสมอ

## 🎯 เป้าหมายของการ Load Test

❌ ไม่ใช่แค่ “ยิงให้หนัก”
✅ แต่เพื่อ “หาคอตขวด” (Bottleneck)

ตัวอย่าง Bottleneck ที่พบบ่อย:

DB query ช้า → CPU DB พุ่ง

Memory leak → ระบบช้าขึ้นเรื่อย ๆ

Thread pool ของ backend เต็ม

API Timeout เพราะ downstream service ตัน

Network หรือ Load Balancer เป็นคอขวด

QA ต้อง วัด เพื่อให้ Dev รู้ว่าต้องแก้ตรงไหน

## Performance Testing with K6

K6 เป็นเครื่องมือโอเพ่นซอร์สสำหรับการทำ Performance Testing ที่ใช้งานง่ายและมีประสิทธิภาพ โดยมีคุณสมบัติเด่นดังนี้:

- เขียนสคริปต์ทดสอบด้วย JavaScript
- รองรับการรันแบบ Local และ Cloud
- มี Dashboard สำหรับวิเคราะห์ผลการทดสอบ

### ตัวอย่างสคริปต์ K6

```javascript
import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate } from 'k6/metrics';
export let errorRate = new Rate('errors');
export let options = {
  stages: [
    { duration: '30s', target: 200 }, // ramp up to 200 users
    { duration: '1m', target: 200 },  // stay at 200 users
    { duration: '30s', target: 0 }     // ramp down to 0 users
  ]
};

export default function () {
  let res = http.get('https://test-api.example.com/data');
  let success = check(res, {
    'status is 200': (r) => r.status === 200,
    'response time < 500ms': (r) => r.timings.duration < 500,
  });
  errorRate.add(!success);
  sleep(1);
}
```

### การรันสคริปต์ K6

บันทึกสคริปต์ข้างต้นในไฟล์ชื่อ `load_test.js` แล้วรันคำสั่งต่อไปนี้ในเทอร์มินัล:

```bash
k6 run load_test.js
```

### การวิเคราะห์ผลลัพธ์

หลังจากรันสคริปต์ K6 เสร็จสิ้น คุณจะได้รับรายงานสรุปผลการทดสอบที่ประกอบด้วย Metrics ต่าง ๆ เช่น RPS, Latency, Error Rate และ Percentiles (p95, p99) ซึ่งคุณสามารถใช้ข้อมูลเหล่านี้ในการวิเคราะห์ประสิทธิภาพของระบบและหาจุดบกพร่องที่ต้องแก้ไขต่อไป

## สรุป

Performance Testing เป็นกระบวนการสำคัญในการประเมินความสามารถของระบบในการรองรับโหลดที่หลากหลาย การใช้เครื่องมือเช่น K6 ช่วยให้การทดสอบเป็นไปอย่างมีประสิทธิภาพและง่ายดาย การวิเคราะห์ผลลัพธ์จากการทดสอบจะช่วยให้ทีมพัฒนาระบบสามารถปรับปรุงประสิทธิภาพและความเสถียรของระบบได้อย่างต่อเนื่อง

## Lab performance Testing with K6

***pre-requisite***

- Install Makefile
- Install docker & docker-compose

### Run performance test with k6

1. Start influxdb & grafana.

 ```bash
 make run-influxdb-grafana
 ```

2. Run performance test with k6.

 ```bash
 make run-k6
 ```

3. Access grafana dashboard: http://localhost:3000

- Default username/password: admin/admin
- Import dashboard from file: ./grafana/performance-test-dashboard.json
- Datasource: InfluxDB (http://influxdb:8086), Database: k6
  

### Clean up

Remove influxdb & grafana containers and volumes 

 ```bash
 make cleanup
 ```