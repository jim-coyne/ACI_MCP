#!/usr/bin/env node

/**
 * Quick Test Script
 * 
 * This script provides a simple way to verify that the ACI MCP server
 * components are working correctly.
 */

import { ACIApiService } from '../build/src/services/aciApi.js';
import { MockAPICServer } from '../build/test/mock-server.js';

console.log('🧪 ACI MCP Server Quick Test\n');

// Start mock server
console.log('📡 Starting Mock APIC Server...');
const mockServer = new MockAPICServer(8443);
mockServer.start();

// Wait for server to start
await new Promise(resolve => setTimeout(resolve, 2000));

try {
  // Test API service
  console.log('🔧 Testing ACI API Service...');
  
  const config = {
    apicUrl: 'http://localhost:8443',
    username: 'admin',
    password: 'admin',
    validateCerts: false,
    timeout: 5000
  };
  
  const aciApi = new ACIApiService(config);
  
  // Test authentication
  console.log('🔐 Testing authentication...');
  await aciApi.authenticate();
  console.log('✅ Authentication successful!');
  
  // Test basic operations
  console.log('🏢 Testing list tenants...');
  const tenants = await aciApi.listTenants();
  console.log(`✅ Found ${tenants.imdata?.length || 0} tenants`);
  
  console.log('💚 Testing fabric health...');
  const health = await aciApi.getFabricHealth();
  console.log(`✅ Fabric health: ${health.imdata?.[0]?.fabricHealthTotal?.attributes?.cur || 'Unknown'}`);
  
  console.log('🚨 Testing faults...');
  const faults = await aciApi.listFaults();
  console.log(`✅ Found ${faults.imdata?.length || 0} faults`);
  
  console.log('🖥️  Testing nodes...');
  const nodes = await aciApi.listNodes();
  console.log(`✅ Found ${nodes.imdata?.length || 0} nodes`);
  
  console.log('\n🎉 All tests passed! The ACI MCP Server is working correctly.');

} catch (error) {
  console.error('❌ Test failed:', error.message);
  process.exit(1);
} finally {
  console.log('\n🛑 Stopping mock server...');
  mockServer.stop();
}

console.log('✨ Quick test completed successfully!');
process.exit(0);