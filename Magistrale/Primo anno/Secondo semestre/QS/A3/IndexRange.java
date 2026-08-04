public class IndexRange {

      public static int[] rangeSearch(int[] a, int loKey, int hiKey) {//A

        if (a == null || a.length == 0)//B
            return null;//B

        if (loKey > hiKey) {//C
            int temp = loKey;//D
            loKey = hiKey;//E
            hiKey = temp;//F
        }

        int firstIndex = -1;//G
        int lastIndex  = -1;//H
        int i          = 0;//I

        while (i < a.length) {//J
            if (a[i] >= loKey && a[i] <= hiKey) {//K
                if (firstIndex == -1)//L
                    firstIndex = i;//M
                lastIndex = i;//N
            }
            i = i + 1;//O
        }

        if (firstIndex == -1) {//P
            return null;//P
        } else {
            int[] result = new int[2];//R
            result[0]   = firstIndex;//S
            result[1]   = lastIndex;//T
            return result;//U         
        }
    }
}