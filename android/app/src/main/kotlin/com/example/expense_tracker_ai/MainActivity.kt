package com.example.expense_tracker_ai

import android.Manifest
import android.content.pm.PackageManager
import android.database.Cursor
import android.net.Uri
import android.os.Bundle
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.expense_tracker_ai/sms"
    private val SMS_PERMISSION_CODE = 100
    
    private var pendingPermissionResult: MethodChannel.Result? = null

    // Bank sender patterns - generic to support any bank
    private val bankPatterns = listOf(
        "icici", "hdfc", "sbi", "axis", "kotak", "pnb", "bob", 
        "canara", "union", "idbi", "indus", "yes", "rbl", 
        "federal", "bandhan", "citi", "stan", "hsbc", "dbs",
        "paytm", "phonpe", "gpay", "amazonpay"
    )

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "requestSmsPermission" -> {
                    if (hasSmsPermission()) {
                        result.success(true)
                    } else {
                        pendingPermissionResult = result
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(Manifest.permission.READ_SMS, Manifest.permission.RECEIVE_SMS),
                            SMS_PERMISSION_CODE
                        )
                    }
                }
                "hasSmsPermission" -> {
                    result.success(hasSmsPermission())
                }
                "getSmsMessages" -> {
                    if (hasSmsPermission()) {
                        val startDate = call.argument<Long>("startDate") ?: 0L
                        val endDate = call.argument<Long>("endDate") ?: System.currentTimeMillis()
                        val messages = getSmsMessages(startDate, endDate)
                        result.success(messages)
                    } else {
                        result.error("PERMISSION_DENIED", "SMS permission not granted", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        
        if (requestCode == SMS_PERMISSION_CODE) {
            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingPermissionResult?.success(granted)
            pendingPermissionResult = null
        }
    }

    private fun hasSmsPermission(): Boolean {
        return ContextCompat.checkSelfPermission(this, Manifest.permission.READ_SMS) == PackageManager.PERMISSION_GRANTED
    }

    private fun isBankSender(address: String): Boolean {
        val lowerAddress = address.lowercase()
        return bankPatterns.any { lowerAddress.contains(it) }
    }

    private fun isTransactionMessage(body: String): Boolean {
        val lowerBody = body.lowercase()
        
        // Must contain amount indicator
        val hasAmount = lowerBody.contains("rs ") || 
                        lowerBody.contains("rs.") || 
                        lowerBody.contains("inr") ||
                        Regex("₹\\s*[\\d,]+").containsMatchIn(body)
        
        // Must be a transaction (debit or credit)
        val isTransaction = lowerBody.contains("debited") || 
                           lowerBody.contains("credited") ||
                           lowerBody.contains("withdrawn") ||
                           lowerBody.contains("deposited") ||
                           lowerBody.contains("received") ||
                           lowerBody.contains("paid to") ||
                           lowerBody.contains("sent to") ||
                           lowerBody.contains("sent rs") ||
                           lowerBody.contains("purchase") ||
                           lowerBody.contains("payment of") ||
                           lowerBody.contains("txn of") ||
                           lowerBody.contains("transferred")
        
        // Must NOT be promotional
        val isPromo = lowerBody.contains("offer") ||
                     lowerBody.contains("cashback") ||
                     lowerBody.contains("congratulations") ||
                     lowerBody.contains("apply now") ||
                     lowerBody.contains("pre-approved") ||
                     lowerBody.contains("otp is") ||
                     lowerBody.contains("otp:") ||
                     lowerBody.contains("one time password")
        
        return hasAmount && isTransaction && !isPromo
    }

    private fun getSmsMessages(startDate: Long, endDate: Long): List<Map<String, Any?>> {
        val messages = mutableListOf<Map<String, Any?>>()
        
        try {
            val uri = Uri.parse("content://sms/inbox")
            val projection = arrayOf("_id", "address", "body", "date")
            val selection = "date >= ? AND date <= ?"
            val selectionArgs = arrayOf(startDate.toString(), endDate.toString())
            val sortOrder = "date DESC"
            
            val cursor: Cursor? = contentResolver.query(uri, projection, selection, selectionArgs, sortOrder)
            
            cursor?.use {
                val addressIndex = it.getColumnIndex("address")
                val bodyIndex = it.getColumnIndex("body")
                val dateIndex = it.getColumnIndex("date")
                
                while (it.moveToNext()) {
                    val address = it.getString(addressIndex) ?: ""
                    val body = it.getString(bodyIndex) ?: ""
                    val date = it.getLong(dateIndex)
                    
                    // Filter: must be from a bank sender AND be a transaction message
                    if (isBankSender(address) && isTransactionMessage(body)) {
                        messages.add(mapOf(
                            "address" to address,
                            "body" to body,
                            "date" to date
                        ))
                    }
                }
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
        
        return messages
    }
}
