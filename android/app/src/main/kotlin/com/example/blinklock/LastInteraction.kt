package com.example.blinklock

object LastInteraction {
    @Volatile
    var timestamp: Long = System.currentTimeMillis()
    
    fun update() {
        timestamp = System.currentTimeMillis()
    }
}
