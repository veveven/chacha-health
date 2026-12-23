bool monthly(Map p)=>p['monthly']==true;
bool premiumAccess(Map p)=>monthly(p)||p['paidSlots']==true;
