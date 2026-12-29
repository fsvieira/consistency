# AGP 9 full-mode: -keep numa classe já NÃO mantém o construtor sem argumentos.
# O WorkManager instancia WorkDatabase_Impl (gerado pelo Room) por reflexão.
-keep class androidx.work.impl.WorkDatabase_Impl {
    <init>();
}
-keep class * extends androidx.room.RoomDatabase {
    public <init>();
}
# Prevenção: o WorkManager também instancia InputMergers por reflexão.
-keep class * extends androidx.work.InputMerger {
    public <init>();
}
