public class IndexOf {
     public static int IndexOf(int[] a, int key) {//A : def a, key
        if (a.length == 0)//B : use a
             return -1;//B

        if (a.length == 1 && a[0] == key)//C : use a, key
             return 0;//C

        int lo = 0;//D : def lo

        int hi = a.length - 1;//E : def hi, use a

        while (lo <= hi) {//F : use lo, hi
            int mid = lo + (hi - lo) / 2;//G : def mid, use lo, hi

            if (key > a[mid])//H : use key, a, mid
               lo = mid + 1;//I: use mid, kill lo, def lo
            else if (key < a[mid])//L : use key, a, mid
               hi = mid - 1;//M : use mid, kill hi, def hi
            else return mid;//N : use mid
           }
        return -1;//O
    }

}