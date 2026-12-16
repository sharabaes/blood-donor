const http = require('http');
const path = require('path');
const fs = require('fs');
const db = require('./src/config/db');

// Helper to make JSON HTTP request to local server
function makeRequest(app, method, url, body = null, token = null) {
  return new Promise((resolve, reject) => {
    const server = app.listen(0, () => {
      const port = server.address().port;
      const headers = {};
      let payload = '';

      if (body) {
        payload = JSON.stringify(body);
        headers['Content-Type'] = 'application/json';
        headers['Content-Length'] = Buffer.byteLength(payload);
      }

      if (token) {
        headers['Authorization'] = `Bearer ${token}`;
      }

      const req = http.request(
        {
          hostname: '127.0.0.1',
          port,
          path: url,
          method,
          headers,
        },
        (res) => {
          let data = '';
          res.on('data', (chunk) => (data += chunk));
          res.on('end', () => {
            server.close();
            try {
              const parsed = JSON.parse(data);
              resolve({ status: res.statusCode, body: parsed });
            } catch (e) {
              resolve({ status: res.statusCode, raw: data });
            }
          });
        }
      );

      req.on('error', (err) => {
        server.close();
        reject(err);
      });

      if (payload) req.write(payload);
      req.end();
    });
  });
}

// Pure Node.js multipart payload builder
function makeMultipartRequest(app, method, url, fields, files, token = null) {
  return new Promise((resolve, reject) => {
    const boundary = '----WebKitFormBoundary' + Math.random().toString(36).substring(2);
    const chunks = [];

    // Append fields
    for (const [key, val] of Object.entries(fields)) {
      chunks.push(Buffer.from(`--${boundary}\r\nContent-Disposition: form-data; name="${key}"\r\n\r\n${val}\r\n`));
    }

    // Append files
    for (const file of files) {
      chunks.push(
        Buffer.from(
          `--${boundary}\r\nContent-Disposition: form-data; name="${file.fieldname}"; filename="${file.filename}"\r\nContent-Type: ${file.contentType}\r\n\r\n`
        )
      );
      chunks.push(file.content);
      chunks.push(Buffer.from('\r\n'));
    }

    chunks.push(Buffer.from(`--${boundary}--\r\n`));
    const fullBody = Buffer.concat(chunks);

    const server = app.listen(0, () => {
      const port = server.address().port;
      const headers = {
        'Content-Type': `multipart/form-data; boundary=${boundary}`,
        'Content-Length': fullBody.length,
      };
      if (token) headers['Authorization'] = `Bearer ${token}`;

      const req = http.request(
        {
          hostname: '127.0.0.1',
          port,
          path: url,
          method,
          headers,
        },
        (res) => {
          let data = '';
          res.on('data', (chunk) => (data += chunk));
          res.on('end', () => {
            server.close();
            try {
              const parsed = JSON.parse(data);
              resolve({ status: res.statusCode, body: parsed });
            } catch (e) {
              resolve({ status: res.statusCode, raw: data });
            }
          });
        }
      );

      req.on('error', (err) => {
        server.close();
        reject(err);
      });

      req.write(fullBody);
      req.end();
    });
  });
}

async function runTests() {
  console.log('🧪 ============================================================');
  console.log('🧪 COMPREHENSIVE END-TO-END WORKFLOW & SPECIFICATION TEST SUITE');
  console.log('🧪 ============================================================');

  // Allow DB to connect
  await new Promise((r) => setTimeout(r, 2000));
  const app = require('./src/server');

  // Reset test donor to AVAILABLE to ensure test reproducibility
  try {
    await db.query(
      "UPDATE donor_profiles SET availability_status = 'AVAILABLE', last_donation_date = NULL WHERE user_id IN (SELECT id FROM users WHERE email = 'donor@example.com')"
    );
  } catch (e) {
    // ignore
  }

  let passed = 0;
  let failed = 0;

  function assert(condition, testName, details = '') {
    if (condition) {
      console.log(`✅ [PASS] ${testName}`);
      passed++;
    } else {
      console.error(`❌ [FAIL] ${testName}: ${details}`);
      failed++;
    }
  }

  // 1. Log in existing system admin
  console.log('\n--- 1. Testing Administrator Authentication ---');
  const adminLogin = await makeRequest(app, 'POST', '/api/auth/login', {
    email: 'admin@example.com',
    password: 'Password123!',
  });
  assert(adminLogin.status === 200, 'Admin login succeeds', JSON.stringify(adminLogin.body));
  const adminToken = adminLogin.body?.data?.token;

  // 2. Hospital Registration with 4 mandatory legal documents
  console.log('\n--- 2. Testing Hospital Registration with 4 Mandatory Legal Documents ---');
  const testHospitalEmail = `test.hosp.${Date.now()}@example.com`;
  const testHospRegNo = `HOSP-TEST-${Date.now().toString().slice(-5)}`;

  const dummyDoc = Buffer.from('%PDF-1.4 dummy document content for verification test');

  const fields = {
    name: 'Dr. S. Ramanathan',
    email: testHospitalEmail,
    phone: '+91 98401 99999',
    password: 'HospitalPass123!',
    hospital_name: 'Sunrise Specialty Trauma Care',
    registration_number: testHospRegNo,
    address: '100 GST Road, Guindy',
    city: 'Chennai',
  };

  const files = [
    { fieldname: 'reg_certificate', filename: 'hosp_reg.pdf', contentType: 'application/pdf', content: dummyDoc },
    { fieldname: 'owner_pan', filename: 'owner_pan.pdf', contentType: 'application/pdf', content: dummyDoc },
    { fieldname: 'ownership_proof', filename: 'ownership.pdf', contentType: 'application/pdf', content: dummyDoc },
    { fieldname: 'admin_id_proof', filename: 'admin_id.pdf', contentType: 'application/pdf', content: dummyDoc },
  ];

  const hospRegRes = await makeMultipartRequest(app, 'POST', '/api/auth/register-hospital', fields, files);
  assert(hospRegRes.status === 201, 'Hospital registration succeeds with documents', JSON.stringify(hospRegRes.body));
  assert(
    hospRegRes.body?.data?.verification_status === 'pending_verification',
    'Hospital initial status is pending_verification',
    hospRegRes.body?.data?.verification_status
  );
  const newHospitalToken = hospRegRes.body?.data?.token;
  const newHospitalId = hospRegRes.body?.data?.user?.profile?.id;

  // 3. Pending Hospital blocked from protected emergency dispatch operations
  console.log('\n--- 3. Testing Protected Authorization for Pending Organizations ---');
  const blockedRequest = await makeRequest(
    app,
    'POST',
    '/api/requests',
    {
      blood_group: 'B+',
      component_type: 'RBC',
      quantity_required: 1,
      urgency: 'HIGH',
      required_by: new Date(Date.now() + 86400000).toISOString(),
      location: 'Sunrise Ward 1',
    },
    newHospitalToken
  );
  assert(
    blockedRequest.status === 403,
    'Pending hospital is blocked from creating blood requests (HTTP 403)',
    `Status: ${blockedRequest.status}`
  );

  // 4. Admin reviews hospital registrations and approves
  console.log('\n--- 4. Testing Admin Hospital Verification & Approval ---');
  const hospList = await makeRequest(
    app,
    'GET',
    '/api/admin/verifications/hospitals?status=pending_verification',
    null,
    adminToken
  );
  assert(hospList.status === 200, 'Admin fetches pending hospital verifications', JSON.stringify(hospList.body));
  const foundPending = hospList.body?.data?.find((h) => h.id === newHospitalId);
  assert(foundPending !== undefined, 'Newly registered hospital appears in admin pending verifications list');

  const approveRes = await makeRequest(
    app,
    'PUT',
    `/api/admin/verifications/hospitals/${newHospitalId}/approve`,
    {},
    adminToken
  );
  assert(approveRes.status === 200, 'Admin approves hospital registration', JSON.stringify(approveRes.body));

  // 5. Approved hospital can now create blood request
  console.log('\n--- 5. Testing Blood Request Creation with Unique Reference & Targeted Matching ---');
  const createReqRes = await makeRequest(
    app,
    'POST',
    '/api/requests',
    {
      blood_group: 'O-',
      component_type: 'RBC',
      quantity_required: 1,
      urgency: 'CRITICAL',
      patient_reference: 'PAT-CRIT-9901',
      required_by: new Date(Date.now() + 86400000).toISOString(),
      location: 'Emergency Trauma Room 4',
    },
    newHospitalToken
  );
  assert(createReqRes.status === 201, 'Approved hospital creates emergency blood request', JSON.stringify(createReqRes.body));
  const createdReq = createReqRes.body?.data?.request;
  const reqRef = createReqRes.body?.data?.request_reference;
  assert(reqRef && reqRef.startsWith('REQ-'), `Generated unique request reference: ${reqRef}`);

  // 6. Donor logs in and accepts emergency request
  console.log('\n--- 6. Testing Donor Acceptance & Scoped Notification ---');
  const donorLogin = await makeRequest(app, 'POST', '/api/auth/login', {
    email: 'donor@example.com',
    password: 'Password123!',
  });
  assert(donorLogin.status === 200, 'Donor login succeeds', JSON.stringify(donorLogin.body));
  const donorToken = donorLogin.body?.data?.token;

  // Donor checks notifications
  const donorNotifs = await makeRequest(app, 'GET', '/api/notifications', null, donorToken);
  assert(donorNotifs.status === 200, 'Donor retrieves scoped notifications');
  const matchingNotif = donorNotifs.body?.data?.find((n) => n.request_id === createdReq.id);
  assert(matchingNotif !== undefined, 'Targeted emergency notification delivered to compatible donor');

  // Donor responds ACCEPT
  const acceptRes = await makeRequest(
    app,
    'POST',
    `/api/notifications/${matchingNotif.id}/respond`,
    { response: 'ACCEPTED' },
    donorToken
  );
  assert(acceptRes.status === 200, 'Donor accepts emergency blood request', JSON.stringify(acceptRes.body));

  // 7. Hospital manually confirms physical receipt of blood donation
  console.log('\n--- 7. Testing Hospital Manual Donation Receipt Confirmation ---');
  const donorProfileId = (await db.query('SELECT id FROM donor_profiles WHERE user_id = ?', [donorLogin.body.data.user.id]))[0].id;

  const confirmReceiptRes = await makeRequest(
    app,
    'POST',
    `/api/requests/${createdReq.id}/confirm-receipt`,
    {
      donor_id: donorProfileId,
      confirmed_blood_group: 'O-',
      component_type: 'RBC',
      units_received: 1,
      remarks: 'Donation collection completed successfully in sterile blood pouch.',
    },
    newHospitalToken
  );
  assert(confirmReceiptRes.status === 201, 'Hospital confirms donation receipt', JSON.stringify(confirmReceiptRes.body));
  const receiptId = confirmReceiptRes.body?.data?.receipt_id;
  const receiptRef = confirmReceiptRes.body?.data?.receipt_reference;
  assert(receiptRef && receiptRef.startsWith('REC-'), `Generated unique receipt reference: ${receiptRef}`);

  // Test duplicate confirmation prevention
  const dupReceiptRes = await makeRequest(
    app,
    'POST',
    `/api/requests/${createdReq.id}/confirm-receipt`,
    {
      donor_id: donorProfileId,
      confirmed_blood_group: 'O-',
      component_type: 'RBC',
      units_received: 1,
    },
    newHospitalToken
  );
  assert(dupReceiptRes.status === 400, 'Duplicate receipt confirmation correctly rejected (HTTP 400)');

  // 8. Admin reviews confirmation and allocates to approved destination blood bank
  console.log('\n--- 8. Testing Admin Verification & Blood Bank Inventory Allocation ---');
  const approvedBanks = await db.query("SELECT id, blood_bank_name FROM blood_banks WHERE verification_status = 'approved'");
  const targetBankId = approvedBanks[0].id;

  const allocateRes = await makeRequest(
    app,
    'POST',
    `/api/admin/receipts/${receiptId}/verify-and-allocate`,
    {
      destination_blood_bank_id: targetBankId,
      verified_blood_group: 'O-',
      verified_component: 'RBC',
      verified_units: 1,
      remarks: 'Validated cold chain storage before blood vault deposit.',
    },
    adminToken
  );
  assert(allocateRes.status === 200, 'Admin verifies donation and commits stock to blood bank', JSON.stringify(allocateRes.body));
  const txnRef = allocateRes.body?.data?.transaction_reference;
  assert(txnRef && txnRef.startsWith('TXN-'), `Generated inventory transaction ledger reference: ${txnRef}`);

  // Test duplicate allocation prevention (idempotency)
  const dupAllocateRes = await makeRequest(
    app,
    'POST',
    `/api/admin/receipts/${receiptId}/verify-and-allocate`,
    {
      destination_blood_bank_id: targetBankId,
      verified_blood_group: 'O-',
      verified_component: 'RBC',
      verified_units: 1,
    },
    adminToken
  );
  assert(dupAllocateRes.status === 400, 'Duplicate stock allocation correctly prevented (HTTP 400)');

  // 9. Verify Complete Request Report API
  console.log('\n--- 9. Testing Complete Request Report (Sections A through E) ---');
  const reportRes = await makeRequest(app, 'GET', `/api/requests/${createdReq.id}/report`, null, adminToken);
  assert(reportRes.status === 200, 'Request report fetched successfully');
  const reportData = reportRes.body?.data;
  assert(reportData?.request_details?.request_reference === reqRef, 'Report Section A: Matches request reference');
  assert(reportData?.hospital_details?.hospital_name === 'Sunrise Specialty Trauma Care', 'Report Section B: Matches hospital name');
  assert(reportData?.donor_details !== null, 'Report Section C: Contains accepted donor details');
  assert(reportData?.timeline_milestones?.length === 9, 'Report Section D: Contains all 9 standardized chronological milestones');
  assert(reportData?.blood_bank_details?.inventory_transaction_reference === txnRef, 'Report Section E: Contains stock addition transaction details');

  // 10. Multi-criteria inventory filtering
  console.log('\n--- 10. Testing Multi-Criteria Inventory Filters ---');
  const filterRes = await makeRequest(
    app,
    'GET',
    `/api/inventory?blood_group=O-&component_type=RBC&status=IN_STOCK`,
    null,
    adminToken
  );
  assert(filterRes.status === 200, 'Multi-criteria inventory filter query succeeds');
  assert(Array.isArray(filterRes.body?.data), 'Returns filtered inventory array');

  console.log('\n============================================================');
  console.log(`🏁 TEST RESULTS: ${passed} PASSED, ${failed} FAILED`);
  console.log('============================================================\n');

  if (failed === 0) {
    console.log('🎉 ALL INTEGRATION SCENARIOS COMPLETED WITH 100% SUCCESS!');
    process.exit(0);
  } else {
    console.error('❌ Some test scenarios failed.');
    process.exit(1);
  }
}

runTests().catch((err) => {
  console.error('FATAL TEST ERROR:', err);
  process.exit(1);
});
